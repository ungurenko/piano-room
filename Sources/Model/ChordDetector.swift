import Foundation

/// Названия нот для строки над клавиатурой и для подписей клавиш.
enum NoteLabel {
    private static let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    /// Нота с октавой: 60 → «C4».
    static func text(_ note: UInt8) -> String {
        "\(names[Int(note) % 12])\(Int(note) / 12 - 1)"
    }

    /// Только имя ноты без октавы: 61 → «C#».
    static func pitchName(_ note: UInt8) -> String {
        names[Int(note) % 12]
    }
}

/// Определяет название аккорда по нажатым нотам.
enum ChordDetector {
    private struct Shape {
        let suffix: String
        let intervals: [Int]
    }

    /// Порядок задаёт предпочтение, когда два названия подходят одинаково хорошо: простые аккорды раньше.
    private static let shapes: [Shape] = [
        Shape(suffix: "", intervals: [0, 4, 7]),
        Shape(suffix: "m", intervals: [0, 3, 7]),
        Shape(suffix: "7", intervals: [0, 4, 7, 10]),
        Shape(suffix: "maj7", intervals: [0, 4, 7, 11]),
        Shape(suffix: "m7", intervals: [0, 3, 7, 10]),
        Shape(suffix: "6", intervals: [0, 4, 7, 9]),
        Shape(suffix: "m6", intervals: [0, 3, 7, 9]),
        Shape(suffix: "sus4", intervals: [0, 5, 7]),
        Shape(suffix: "sus2", intervals: [0, 2, 7]),
        Shape(suffix: "dim", intervals: [0, 3, 6]),
        Shape(suffix: "aug", intervals: [0, 4, 8]),
        Shape(suffix: "m7b5", intervals: [0, 3, 6, 10]),
        Shape(suffix: "dim7", intervals: [0, 3, 6, 9]),
        Shape(suffix: "add9", intervals: [0, 2, 4, 7])
    ]

    /// Название аккорда или `nil`, если разных нот меньше трёх или набор не похож на известный аккорд.
    ///
    /// Корнем считается нижняя нота, если с ней аккорд складывается.
    /// Иначе берётся лучшее совпадение и пишется обращение: «C/E».
    static func name(for notes: Set<UInt8>) -> String? {
        guard let lowest = notes.min() else { return nil }
        let pitchClasses = Set(notes.map { Int($0) % 12 })
        guard pitchClasses.count >= 3 else { return nil }

        let bass = Int(lowest) % 12
        var best: (root: Int, shape: Int, score: Int)?

        for root in pitchClasses {
            let intervals = pitchClasses.map { ($0 - root + 12) % 12 }.sorted()
            guard let shapeIndex = shapes.firstIndex(where: { $0.intervals == intervals }) else { continue }
            let score = (root == bass ? 0 : 1000) + shapeIndex
            if best == nil || score < best!.score {
                best = (root, shapeIndex, score)
            }
        }

        guard let best else { return nil }
        let rootName = NoteLabel.pitchName(UInt8(best.root))
        let name = rootName + shapes[best.shape].suffix
        return best.root == bass ? name : "\(name)/\(NoteLabel.pitchName(UInt8(bass)))"
    }
}
