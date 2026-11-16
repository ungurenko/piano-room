import SwiftUI

// MARK: - Линии

/// Волосяная линия вместо карточки: интерфейс держится на воздухе и тонких границах.
struct Hairline: View {
    var color: Color = Theme.line
    var height: CGFloat = 1

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: height)
    }
}

// MARK: - Словесный знак

struct Wordmark: View {
    var size: CGFloat = 16

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Text("Piano Room")
                .font(Theme.display(size))
                .tracking(-0.01 * size)
                .foregroundStyle(Theme.text)
                .fixedSize()
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Theme.accent)
                .frame(width: max(5, size * 0.34), height: max(5, size * 0.34))
                .offset(y: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Piano Room")
    }
}

// MARK: - Ползунок

/// Тонкий ползунок в духе «Белого листа»: линия 2 pt и светлая ручка.
struct MinimalFader: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    var title: String
    var isEnabled = true
    var step: Double = 0.02

    var body: some View {
        GeometryReader { geometry in
            let width = max(1, geometry.size.width)
            let progress = Self.progress(value: value, in: range)
            let thumbSize: CGFloat = 11
            let thumbX = min(max(0, width * progress - thumbSize / 2), width - thumbSize)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.line)
                    .frame(height: 2)

                Capsule()
                    .fill(isEnabled ? Theme.text : Theme.mutedSoft.opacity(0.45))
                    .frame(width: max(0, width * progress), height: 2)

                Circle()
                    .fill(Color.white)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                isEnabled ? Theme.text : Theme.mutedSoft.opacity(0.7),
                                lineWidth: 1.5
                            )
                    )
                    .frame(width: thumbSize, height: thumbSize)
                    .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .offset(x: thumbX)
            }
            .frame(height: 16)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        guard isEnabled else { return }
                        let ratio = min(max(0, gesture.location.x / width), 1)
                        value = range.lowerBound + Double(ratio) * (range.upperBound - range.lowerBound)
                    }
            )
        }
        .frame(height: 16)
        .opacity(isEnabled ? 1 : 0.5)
        .allowsHitTesting(isEnabled)
        .accessibilityRepresentation {
            Slider(value: $value, in: range) {
                Text(title)
            }
            .labelsHidden()
            .accessibilityLabel(title)
        }
    }

    private static func progress(value: Double, in range: ClosedRange<Double>) -> CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return CGFloat((value - range.lowerBound) / span)
    }
}

// MARK: - Круглая ручка

/// Кольцо 270° с числом внутри. Тянется вверх-вниз, двойной клик возвращает значение по умолчанию,
/// действия VoiceOver двигают значение на 5 %.
struct RingKnob: View {
    @Binding var value: Double
    var defaultValue: Double
    var isEnabled = true
    var title: String
    var size: CGFloat = 76

    @State private var dragStartValue: Double?
    @State private var isHovering = false

    private static let sweep = 0.75
    private static let startAngle = 135.0
    /// Сколько пунктов тянуть мышью от нуля до единицы.
    private static let dragRange: Double = 200
    private static let step = 0.05

    private var lineWidth: CGFloat { 6 }
    private var isDragging: Bool { dragStartValue != nil }

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: Self.sweep)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(Self.startAngle))

            Circle()
                .trim(from: 0, to: Self.sweep * min(max(value, 0), 1))
                .stroke(arcColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(Self.startAngle))

            Text("\(Int((min(max(value, 0), 1) * 100).rounded()))")
                .font(Theme.ui(20, weight: .semibold))
                .foregroundStyle(isEnabled ? Theme.text : Theme.muted)
                .monospacedDigit()
        }
        .padding(lineWidth / 2)
        .frame(width: size, height: size)
        .contentShape(Circle())
        .opacity(isEnabled ? 1 : 0.6)
        .onHover { isHovering = $0 }
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { gesture in
                    guard isEnabled else { return }
                    let start = dragStartValue ?? value
                    dragStartValue = start
                    value = Self.clamp(start - gesture.translation.height / Self.dragRange)
                }
                .onEnded { _ in dragStartValue = nil }
        )
        .simultaneousGesture(
            TapGesture(count: 2).onEnded {
                guard isEnabled else { return }
                value = defaultValue
            }
        )
        .pointerStyle(isEnabled ? .rowResize : .default)
        .help("\(title): тяните вверх и вниз, двойной клик возвращает исходное")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(Int((value * 100).rounded())) процентов")
        .accessibilityAdjustableAction { direction in
            guard isEnabled else { return }
            switch direction {
            case .increment: value = Self.clamp(value + Self.step)
            case .decrement: value = Self.clamp(value - Self.step)
            @unknown default: break
            }
        }
    }

    private var arcColor: Color {
        guard isEnabled else { return Theme.mutedSoft.opacity(0.6) }
        return isDragging || isHovering ? Theme.accentDeep : Theme.accent
    }

    private static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}

// MARK: - Вертикальный ползунок

/// Вертикальный ползунок для эквалайзера. Метка посередине показывает «ровно».
struct VerticalFader: View {
    @Binding var value: Double
    var title: String
    var isEnabled = true
    var centerMark = true

    private let trackWidth: CGFloat = 4
    private let thumbSize: CGFloat = 16

    @State private var isHovering = false

    var body: some View {
        GeometryReader { geometry in
            let height = max(1, geometry.size.height)
            let travel = max(1, height - thumbSize)
            let thumbY = (1 - min(max(value, 0), 1)) * travel

            ZStack(alignment: .top) {
                Capsule()
                    .fill(Theme.line)
                    .frame(width: trackWidth, height: height)
                    .frame(maxWidth: .infinity)

                if centerMark {
                    Rectangle()
                        .fill(Theme.mutedSoft)
                        .frame(width: 12, height: 1)
                        .offset(y: thumbSize / 2 + travel / 2)
                        .frame(maxWidth: .infinity)
                }

                Circle()
                    .fill(Color.white)
                    .overlay(
                        Circle().strokeBorder(thumbColor, lineWidth: 2)
                    )
                    .frame(width: thumbSize, height: thumbSize)
                    .shadow(color: .black.opacity(0.10), radius: 1.5, x: 0, y: 1)
                    .offset(y: thumbY)
                    .frame(maxWidth: .infinity)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        guard isEnabled else { return }
                        let ratio = (gesture.location.y - thumbSize / 2) / travel
                        value = min(max(1 - Double(ratio), 0), 1)
                    }
            )
        }
        .opacity(isEnabled ? 1 : 0.6)
        .onHover { isHovering = $0 }
        .pointerStyle(isEnabled ? .rowResize : .default)
        .accessibilityRepresentation {
            Slider(value: $value, in: 0...1) {
                Text(title)
            }
            .labelsHidden()
            .accessibilityLabel(title)
        }
    }

    private var thumbColor: Color {
        guard isEnabled else { return Theme.mutedSoft }
        return isHovering ? Theme.accentDeep : Theme.accent
    }

}

// MARK: - Индикатор уровня

/// Вертикальная полоска: показывает, как громко звучит выход прямо сейчас.
struct LevelMeterView: View {
    /// От 0 до 1.
    let level: Double

    var body: some View {
        let value = min(1, max(0, level))
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Capsule().fill(Theme.line)
                Capsule()
                    .fill(value > 0.92 ? Theme.accent : Theme.success)
                    .frame(height: geometry.size.height * value)
            }
        }
        .frame(width: 8)
        .animation(.linear(duration: 0.05), value: value)
        .accessibilityHidden(true)
    }
}

// MARK: - Тумблер в шапке

struct PillSwitch: View {
    let isOn: Bool

    var body: some View {
        Capsule()
            .fill(isOn ? Theme.text : Color(hex: 0xE4E4EA))
            .frame(width: 27, height: 16)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 12, height: 12)
                    .padding(2)
                    .shadow(color: .black.opacity(0.14), radius: 1, x: 0, y: 1)
            }
            .animation(.easeOut(duration: 0.16), value: isOn)
    }
}

// MARK: - Кнопка-иконка

struct IconButton: View {
    let systemName: String
    let title: String
    var action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(isHovering ? Theme.text : Theme.muted)
                .frame(width: 30, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isHovering ? Theme.hover : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(title)
        .accessibilityLabel(title)
    }
}

// MARK: - Кнопка-пилюля

/// Контурная кнопка действия: на наведении заливается чернилами.
struct OutlinePillButton: View {
    let title: String
    var systemImage: String? = nil
    var isEnabled = true
    var action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 9, weight: .bold))
                }
                Text(title)
                    .font(Theme.ui(12, weight: .medium))
            }
            .foregroundStyle(isHovering ? Color.white : Theme.text)
            .padding(.horizontal, 14)
            .frame(height: 32)
            .background(
                Capsule()
                    .fill(isHovering ? Theme.text : Color.clear)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Theme.text.opacity(isHovering ? 1 : 0.85), lineWidth: 1)
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
    }
}
