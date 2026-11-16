import Foundation
import os
import Synchronization

/// Пиковый уровень выходного сигнала для индикатора на экране.
///
/// Пишет тап на общем микшере (отдельный поток, не звуковой). Интерфейс не опрашивает
/// уровень по таймеру: слушатель вызывается только когда округлённое значение изменилось,
/// поэтому в тишине приложение ничего не перерисовывает.
final class LevelMeter: Sendable {
    /// Столько ступеней в шкале от −60 дБ до 0 дБ.
    static let steps = 48

    private let bits = Atomic<UInt32>(0)
    private let lastStep = Atomic<Int>(0)
    private let listener = OSAllocatedUnfairLock<(@Sendable (Double) -> Void)?>(initialState: nil)

    /// Вызывается с потока тапа; значение от 0 до 1.
    var onLevelChange: (@Sendable (Double) -> Void)? {
        get { listener.withLock { $0 } }
        set { listener.withLock { $0 = newValue } }
    }

    /// Пик с медленным спадом: быстрый удар виден сразу, затухание плавное.
    func record(_ peak: Float) {
        let previous = Float(bitPattern: bits.load(ordering: .relaxed))
        var next = max(peak, previous * Self.decayPerBlock)
        if next < 0.000_001 { next = 0 }
        bits.store(next.bitPattern, ordering: .relaxed)

        let step = Self.step(for: next)
        if lastStep.exchange(step, ordering: .relaxed) != step {
            onLevelChange?(Double(step) / Double(Self.steps))
        }
    }

    /// Блок тапа около 21 мс: за секунду уровень падает примерно в 100 раз.
    private static let decayPerBlock: Float = 0.9

    static func step(for peak: Float) -> Int {
        guard peak > 0 else { return 0 }
        let decibels = 20 * log10(Double(peak))
        let scaled = (decibels + 60) / 60
        return Int((min(1, max(0, scaled)) * Double(steps)).rounded())
    }
}
