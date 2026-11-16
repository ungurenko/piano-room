import SwiftUI

// MARK: - Вид инструмента

/// Грубое деление звуков на пять видов: от него зависят значок и цвет карточки.
enum InstrumentKind {
    case piano
    case electric
    case organ
    case strings
    case pad

    init(_ instrument: Instrument) {
        switch instrument.source {
        case .grandPiano, .sampledPiano:
            self = .piano
        case .gm:
            switch instrument.category {
            case .piano:
                self = (instrument.gmProgram ?? 0) < 4 ? .piano : .electric
            case .organ, .reed, .pipe, .brass:
                self = .organ
            case .strings, .ensemble, .guitar, .bass:
                self = .strings
            case .synthPad, .synthLead, .synthFX:
                self = .pad
            default:
                self = .electric
            }
        }
    }

    var tint: Theme.Tint {
        switch self {
        case .piano: Theme.tintPiano
        case .electric: Theme.tintElectric
        case .organ: Theme.tintOrgan
        case .strings: Theme.tintStrings
        case .pad: Theme.tintPad
        }
    }
}

// MARK: - Значок инструмента

/// Простые значки, нарисованные линиями: клавиши, электропиано, трубы органа, струны, волна.
struct InstrumentGlyph: View {
    let kind: InstrumentKind
    var color: Color

    var body: some View {
        Canvas { context, size in
            let unit = min(size.width, size.height) / 24
            let transform = CGAffineTransform(scaleX: unit, y: unit)
            let stroke = StrokeStyle(lineWidth: 1.8 * unit, lineCap: .round, lineJoin: .round)

            func stroked(_ path: Path, opacity: Double = 1) {
                context.stroke(path.applying(transform), with: .color(color.opacity(opacity)), style: stroke)
            }
            func filled(_ path: Path) {
                context.fill(path.applying(transform), with: .color(color))
            }

            switch kind {
            case .piano:
                stroked(Path(roundedRect: CGRect(x: 2.5, y: 4.5, width: 19, height: 15), cornerRadius: 2.5))
                var separators = Path()
                for x in [9.0, 15.0] {
                    separators.move(to: CGPoint(x: x, y: 13))
                    separators.addLine(to: CGPoint(x: x, y: 19.5))
                }
                stroked(separators)
                for x in [9.0, 15.0] {
                    filled(Path(roundedRect: CGRect(x: x - 1.7, y: 4.5, width: 3.4, height: 8.5), cornerRadius: 1))
                }

            case .electric:
                stroked(Path(roundedRect: CGRect(x: 2.5, y: 10.5, width: 19, height: 9.5), cornerRadius: 2.5))
                var separators = Path()
                for x in [8.8, 15.2] {
                    separators.move(to: CGPoint(x: x, y: 14.5))
                    separators.addLine(to: CGPoint(x: x, y: 20))
                }
                stroked(separators)
                for x in [6.0, 12.0, 18.0] {
                    filled(Path(ellipseIn: CGRect(x: x - 1.7, y: 4.3, width: 3.4, height: 3.4)))
                }

            case .organ:
                let pipes: [(x: Double, top: Double)] = [(3, 13), (8, 7), (13, 3.5), (18, 9.5)]
                for pipe in pipes {
                    filled(Path(roundedRect: CGRect(x: pipe.x, y: pipe.top, width: 3.2, height: 20.5 - pipe.top),
                                cornerRadius: 1.6))
                }

            case .strings:
                // Скрипка: гриф с завитком и корпус из двух овалов.
                var neck = Path()
                neck.move(to: CGPoint(x: 12, y: 5.5))
                neck.addLine(to: CGPoint(x: 12, y: 12))
                stroked(neck)
                filled(Path(ellipseIn: CGRect(x: 10.4, y: 2.2, width: 3.2, height: 3.2)))
                stroked(Path(ellipseIn: CGRect(x: 8.2, y: 9.4, width: 7.6, height: 5.8)))
                stroked(Path(ellipseIn: CGRect(x: 6.6, y: 13.4, width: 10.8, height: 8)))

            case .pad:
                func wave(centerY: Double) -> Path {
                    var path = Path()
                    path.move(to: CGPoint(x: 2.5, y: centerY))
                    path.addCurve(
                        to: CGPoint(x: 12, y: centerY),
                        control1: CGPoint(x: 5.5, y: centerY - 6),
                        control2: CGPoint(x: 8.5, y: centerY - 6)
                    )
                    path.addCurve(
                        to: CGPoint(x: 21.5, y: centerY),
                        control1: CGPoint(x: 15.5, y: centerY + 6),
                        control2: CGPoint(x: 18.5, y: centerY + 6)
                    )
                    return path
                }
                stroked(wave(centerY: 9))
                stroked(wave(centerY: 16), opacity: 0.45)
            }

        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}

// MARK: - Сетка карточек

/// Девять избранных звуков и кнопка «Все 132»: пять колонок, два ряда, без прокрутки.
struct InstrumentGrid: View {
    @Environment(AppState.self) private var state

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: Theme.Layout.cardGap),
            count: Theme.Layout.instrumentColumns
        )
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Layout.cardGap) {
            ForEach(InstrumentCatalog.favorites) { instrument in
                InstrumentCard(
                    instrument: instrument,
                    isActive: isActive(instrument),
                    isLoading: state.loadingInstrumentName == instrument.name,
                    shortcut: InstrumentCatalog.shortcut(for: instrument)
                ) {
                    state.selectInstrument(instrument)
                }
                .frame(height: Theme.Layout.cardHeight)
            }

            AllInstrumentsCard {
                state.showAllInstruments = true
            }
            .frame(height: Theme.Layout.cardHeight)
        }
    }

    /// Пока звук загружается, выбранной считается карточка, которую только что нажали.
    private func isActive(_ instrument: Instrument) -> Bool {
        if let loading = state.loadingInstrumentName {
            return loading == instrument.name
        }
        return state.currentInstrument.id == instrument.id
    }
}

// MARK: - Карточка инструмента

private struct InstrumentCard: View {
    let instrument: Instrument
    let isActive: Bool
    let isLoading: Bool
    var shortcut: String?
    let action: () -> Void

    @State private var isHovering = false

    private var kind: InstrumentKind { InstrumentKind(instrument) }

    var body: some View {
        if let key = shortcutKey {
            card.keyboardShortcut(key, modifiers: .command)
        } else {
            card
        }
    }

    private var shortcutKey: KeyEquivalent? {
        guard let shortcut, let character = shortcut.first else { return nil }
        return KeyEquivalent(character)
    }

    private var card: some View {
        Button(action: action) {
            HStack(spacing: Theme.Space.control) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(kind.tint.wash)
                    InstrumentGlyph(kind: kind, color: kind.tint.ink)
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(instrument.name)
                        .font(Theme.ui(14, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(instrument.subtitle)
                        .font(Theme.ui(12))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Space.control)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                if let shortcut {
                    Text("⌘\(shortcut)")
                        .font(Theme.ui(12, weight: .medium).monospacedDigit())
                        .foregroundStyle(isActive ? Theme.accentDeep : Theme.muted)
                        .padding(.top, Theme.Space.related)
                        .padding(.trailing, Theme.Space.control)
                }
            }
            .overlay(alignment: .bottom) {
                if isLoading {
                    LoadingBar()
                        .padding(.horizontal, Theme.Space.control)
                        .padding(.bottom, Theme.Space.related)
                }
            }
        }
        .buttonStyle(CardButtonStyle(isActive: isActive, isHovering: isHovering))
        .onHover { isHovering = $0 }
        .accessibilityLabel("\(instrument.name), \(instrument.subtitle)")
        .accessibilityValue(isLoading ? "Загружается" : (isActive ? "Выбран" : ""))
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

// MARK: - Карточка «Все инструменты»

private struct AllInstrumentsCard: View {
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Space.control) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Theme.hover)
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Theme.textSoft)
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Все \(InstrumentCatalog.all.count)")
                        .font(Theme.ui(14, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text("Каталог и поиск")
                        .font(Theme.ui(12))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Space.control)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                Text("⌘K")
                    .font(Theme.ui(12, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .padding(.top, Theme.Space.related)
                    .padding(.trailing, Theme.Space.control)
            }
        }
        .buttonStyle(CardButtonStyle(isActive: false, isHovering: isHovering, isDashed: true))
        .keyboardShortcut("0", modifiers: .command)
        .onHover { isHovering = $0 }
        .accessibilityLabel("Все \(InstrumentCatalog.all.count) инструмента")
        .accessibilityHint("Открывает каталог с поиском")
    }
}

// MARK: - Поверхность карточки

/// Общий вид карточки: обычная, под курсором, нажатая, выбранная.
private struct CardButtonStyle: ButtonStyle {
    let isActive: Bool
    let isHovering: Bool
    var isDashed = false

    private let radius: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return configuration.label
            .background(shape.fill(fill(pressed: configuration.isPressed)))
            .overlay(border(shape))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(shape)
    }

    private func fill(pressed: Bool) -> Color {
        if isActive { return Theme.accentWash }
        if pressed { return Theme.lineSoft }
        return isHovering ? Theme.hover : Color.white
    }

    @ViewBuilder
    private func border(_ shape: RoundedRectangle) -> some View {
        if isActive {
            shape.strokeBorder(Theme.accent, lineWidth: 1.5)
        } else if isDashed {
            shape.strokeBorder(
                isHovering ? Theme.muted : Theme.mutedSoft,
                style: StrokeStyle(lineWidth: 1, dash: [4, 4])
            )
        } else {
            shape.strokeBorder(isHovering ? Color(hex: 0xD2D2DA) : Theme.line, lineWidth: 1)
        }
    }
}

// MARK: - Полоска загрузки

/// Бегущая полоска на нижней кромке карточки, пока грузится звук.
private struct LoadingBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let period = 1.4

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let phase = reduceMotion
                    ? 0.3
                    : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period) / period
                let segment = geometry.size.width * 0.4
                let x = (geometry.size.width + segment) * phase - segment

                Capsule()
                    .fill(Theme.line)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Theme.accent)
                            .frame(width: segment)
                            .offset(x: x)
                    }
                    .clipShape(Capsule())
            }
        }
        .frame(height: 3)
        .accessibilityHidden(true)
    }
}
