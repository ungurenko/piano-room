import AppKit
import SwiftUI

/// «Белый лист» — спокойная светлая тема Piano Room:
/// белый холст, чернильная типографика, один акцент (красный фетр).
enum Theme {
    // MARK: - Интервалы

    enum Space {
        static let tight: CGFloat = 4
        static let related: CGFloat = 8
        static let control: CGFloat = 12
        static let group: CGFloat = 16
        static let section: CGFloat = 24
        static let spacious: CGFloat = 32
    }

    // MARK: - Раскладка

    /// Все размеры стоят на шкале 4/8: 4, 8, 12, 16, 24, 32, 48, 64 и кратные 4 для высот.
    enum Layout {
        static let headerHeight: CGFloat = 56
        static let horizontalInset: CGFloat = 24
        static let bodyTop: CGFloat = 8
        static let bodyBottom: CGFloat = 24
        /// Промежуток между главными блоками: карточки, педали, строка игры, клавиатура.
        static let sectionGap: CGFloat = 24

        static let cardHeight: CGFloat = 68
        static let cardGap: CGFloat = 8
        static let instrumentColumns = 5

        static let pedalHeight: CGFloat = 216
        /// Между педалями стоит стрелка цепочки эффектов, поэтому промежуток шире.
        static let pedalGap: CGFloat = 16
        static let masterTileWidth: CGFloat = 148

        static let playStripHeight: CGFloat = 48
        static let keyboardMinHeight: CGFloat = 168
        static let keyboardMaxHeight: CGFloat = 288

        /// Меньше этой ширины пять карточек в ряд не помещаются.
        static let windowMinWidth: CGFloat = 1200
        /// Высота, которой хватает всем блокам при самой низкой клавиатуре.
        static let minContentHeight: CGFloat = headerHeight + bodyTop + bodyBottom
            + cardHeight * 2 + cardGap + pedalHeight + playStripHeight
            + keyboardMinHeight + sectionGap * 3
        static let windowDefaultWidth: CGFloat = 1280
        static let windowDefaultHeight: CGFloat = 820
    }

    // MARK: - Палитра

    static let background = Color.white
    static let text = Color(hex: 0x151517)
    static let textSoft = Color(hex: 0x3B3B41)
    /// Вторичный текст: контраст с белым около 6 к 1.
    static let muted = Color(hex: 0x5F5F6A)
    /// Только для декора и отключённых элементов: как текст слишком бледный.
    static let mutedSoft = Color(hex: 0xA2A2AC)

    static let line = Color(hex: 0xEDEDF1)
    static let lineSoft = Color(hex: 0xF4F4F7)
    static let hover = Color(hex: 0xF6F6F8)

    /// Красный фетр — единственный цветовой акцент интерфейса.
    static let accent = Color(hex: 0xE33B25)
    static let accentDeep = Color(hex: 0xC22C1A)
    static let accentWash = Color(hex: 0xFEF0EC)

    static let success = Color(hex: 0x2FA45E)

    // MARK: - Цвет значков инструментов

    /// Фон и цвет значка карточки инструмента.
    struct Tint {
        let wash: Color
        let ink: Color
    }

    static let tintPiano = Tint(wash: Color(hex: 0xFDEBE5), ink: Color(hex: 0xC22C1A))
    static let tintElectric = Tint(wash: Color(hex: 0xE2F3EA), ink: Color(hex: 0x1E7A4A))
    static let tintOrgan = Tint(wash: Color(hex: 0xFFF0CC), ink: Color(hex: 0x946000))
    static let tintStrings = Tint(wash: Color(hex: 0xE1EDFA), ink: Color(hex: 0x2A5FA6))
    static let tintPad = Tint(wash: Color(hex: 0xFBE3EE), ink: Color(hex: 0xA3305A))

    static let keyBlackTop = Color(hex: 0x26262B)
    static let keyBlackBottom = Color(hex: 0x111114)
    static let keyBorder = Color(hex: 0xE6E6EC)
    static let keyWhiteTop = Color(hex: 0xFFFFFF)
    static let keyWhiteBottom = Color(hex: 0xF8F8FA)
    static let keyPressed = Color(hex: 0xFFF0EC)

    // MARK: - Типографика

    enum DisplayWeight {
        case regular
        case bold
    }

    enum UIWeight {
        case light
        case regular
        case medium
        case semibold
        case bold
    }

    /// Gran — дисплейный шрифт: имя инструмента, логотип, крупные цифры.
    /// Если шрифт не зарегистрирован (превью, тесты), спокойно берём системный.
    @MainActor
    static func display(_ size: CGFloat, weight: DisplayWeight = .bold) -> Font {
        let name = weight == .bold ? "Gran-Bold" : "Gran-Regular"
        if NSFont(name: name, size: size) != nil {
            return .custom(name, fixedSize: size)
        }
        return .system(size: size, weight: weight == .bold ? .bold : .regular)
    }

    /// Onest — интерфейсный шрифт: подписи, списки, подсказки, клавиатура.
    @MainActor
    static func ui(_ size: CGFloat, weight: UIWeight = .regular) -> Font {
        let name: String
        let systemWeight: Font.Weight
        switch weight {
        case .light:
            name = "Onest-Light"
            systemWeight = .light
        case .regular:
            name = "Onest-Regular"
            systemWeight = .regular
        case .medium:
            name = "Onest-Medium"
            systemWeight = .medium
        case .semibold:
            name = "Onest-SemiBold"
            systemWeight = .semibold
        case .bold:
            name = "Onest-Bold"
            systemWeight = .bold
        }
        if NSFont(name: name, size: size) != nil {
            return .custom(name, fixedSize: size)
        }
        return .system(size: size, weight: systemWeight)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}
