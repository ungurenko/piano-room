import SwiftUI

/// Ряд «педалей» в том порядке, в котором звук идёт через приложение, и плитка громкости.
struct EffectsBoard: View {
    @Environment(AppState.self) private var state

    private static let defaults = EffectUIState()

    var body: some View {
        HStack(spacing: Theme.Layout.pedalGap) {
            HStack(spacing: 0) {
                equalizer
                ChainArrow()
                drive
                ChainArrow()
                chorus
                ChainArrow()
                delay
                ChainArrow()
                reverb
            }

            MasterTile()
                .frame(width: Theme.Layout.masterTileWidth)
        }
        .frame(height: Theme.Layout.pedalHeight)
    }

    // MARK: - Педали

    private var equalizer: some View {
        EffectPedal(title: "Эквалайзер", isOn: state.effects.eqOn, toggle: { state.toggleEQ() }) {
            HStack(spacing: Theme.Space.section) {
                eqBand(
                    title: "Низ",
                    value: Binding(get: { state.effects.eqLow }, set: { state.setEQ(low: $0) })
                )
                eqBand(
                    title: "Верх",
                    value: Binding(get: { state.effects.eqHigh }, set: { state.setEQ(high: $0) })
                )
            }
        }
    }

    private func eqBand(title: String, value: Binding<Double>) -> some View {
        VStack(spacing: Theme.Space.tight) {
            VerticalFader(value: value, title: title, isEnabled: state.effects.eqOn)
                .frame(width: 32, height: 92)
            Text(title)
                .font(Theme.ui(12))
                .foregroundStyle(Theme.muted)
        }
    }

    private var drive: some View {
        EffectPedal(title: "Перегруз", isOn: state.effects.driveOn, toggle: { state.toggleDrive() }) {
            RingKnob(
                value: Binding(get: { state.effects.drive }, set: { state.setDrive($0) }),
                defaultValue: Self.defaults.drive,
                isEnabled: state.effects.driveOn,
                title: "Перегруз"
            )
        }
    }

    private var chorus: some View {
        EffectPedal(title: "Хорус", isOn: state.effects.chorusOn, toggle: { state.toggleChorus() }) {
            RingKnob(
                value: Binding(get: { state.effects.chorus }, set: { state.setChorus($0) }),
                defaultValue: Self.defaults.chorus,
                isEnabled: state.effects.chorusOn,
                title: "Хорус"
            )
        }
    }

    private var delay: some View {
        EffectPedal(title: "Дилей", isOn: state.effects.delayOn, toggle: { state.toggleDelay() }) {
            VStack(spacing: Theme.Space.related) {
                RingKnob(
                    value: Binding(get: { state.effects.delay }, set: { state.setDelay($0) }),
                    defaultValue: Self.defaults.delay,
                    isEnabled: state.effects.delayOn,
                    title: "Дилей"
                )
                HStack(spacing: Theme.Space.related) {
                    Text("Время")
                        .font(Theme.ui(12))
                        .foregroundStyle(Theme.muted)
                    MinimalFader(
                        value: Binding(get: { state.effects.delayTime }, set: { state.setDelayTime($0) }),
                        title: "Время дилея",
                        isEnabled: state.effects.delayOn
                    )
                }
            }
        }
    }

    private var reverb: some View {
        EffectPedal(title: "Реверберация", isOn: state.effects.reverbOn, toggle: { state.toggleReverb() }) {
            VStack(spacing: Theme.Space.related) {
                RingKnob(
                    value: Binding(get: { state.effects.reverb }, set: { state.setReverb($0) }),
                    defaultValue: Self.defaults.reverb,
                    isEnabled: state.effects.reverbOn,
                    title: "Реверберация"
                )
                ReverbSpaceRow()
            }
        }
    }
}

// MARK: - Стрелка цепочки

/// Маленькая стрелка между педалями: звук идёт слева направо.
private struct ChainArrow: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Theme.mutedSoft)
            .frame(width: Theme.Layout.pedalGap)
            .help("Звук проходит педали слева направо")
            .accessibilityHidden(true)
    }
}

// MARK: - Педаль

/// Корпус педали: лампочка и название, элементы управления и большая кнопка «Включено».
struct EffectPedal<Controls: View>: View {
    let title: String
    let isOn: Bool
    let toggle: () -> Void
    @ViewBuilder var controls: Controls

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
    }

    var body: some View {
        VStack(spacing: Theme.Space.related) {
            HStack(spacing: Theme.Space.related) {
                StatusLamp(isOn: isOn)
                Text(title)
                    .font(Theme.ui(13, weight: .semibold))
                    .foregroundStyle(isOn ? Theme.text : Theme.muted)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }

            controls
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            FootSwitch(isOn: isOn, title: title, action: toggle)
        }
        .padding(Theme.Space.control)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(shape.fill(isOn ? Color.white : Theme.hover))
        .overlay(shape.strokeBorder(Theme.line, lineWidth: 1))
        .animation(.easeOut(duration: 0.15), value: isOn)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}

/// Лампочка: красная, когда эффект включён.
private struct StatusLamp: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .fill(isOn ? Theme.accent : Theme.line)
            .frame(width: 8, height: 8)
            .overlay {
                if isOn {
                    Circle().strokeBorder(Theme.accent.opacity(0.2), lineWidth: 3)
                        .frame(width: 14, height: 14)
                }
            }
            .frame(width: 14, height: 14)
            .accessibilityHidden(true)
    }
}

/// Большая кнопка внизу педали. Включено: чернильная. Выключено: контурная.
private struct FootSwitch: View {
    let isOn: Bool
    let title: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(isOn ? "Включено" : "Выключено")
                .font(Theme.ui(12, weight: .medium))
                .foregroundStyle(isOn ? Color.white : Theme.muted)
                .frame(maxWidth: .infinity)
                .frame(height: 32)
        }
        .buttonStyle(FootSwitchStyle(isOn: isOn, isHovering: isHovering))
        .onHover { isHovering = $0 }
        .help(isOn ? "Выключить: \(title)" : "Включить: \(title)")
        .accessibilityLabel(title)
        .accessibilityValue(isOn ? "Включено" : "Выключено")
        .accessibilityAddTraits(.isToggle)
    }
}

private struct FootSwitchStyle: ButtonStyle {
    let isOn: Bool
    let isHovering: Bool

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        return configuration.label
            .background(shape.fill(fill(pressed: configuration.isPressed)))
            .overlay(shape.strokeBorder(isOn ? Color.clear : Color(hex: 0xD2D2DA), lineWidth: 1))
            .contentShape(shape)
    }

    private func fill(pressed: Bool) -> Color {
        if isOn {
            if pressed { return Color.black }
            return isHovering ? Theme.textSoft : Theme.text
        }
        if pressed { return Theme.line }
        return isHovering ? Theme.lineSoft : Color.white
    }
}

// MARK: - Пространство реверберации

/// Выбор пространства и кнопка тонкой настройки: шесть параметров в окошке.
private struct ReverbSpaceRow: View {
    @Environment(AppState.self) private var state
    @State private var showDetails = false

    private var presetName: String {
        ReverbParameters.presets.first { $0.id == state.effects.reverbParameters.presetID }?.name ?? "Пространство"
    }

    var body: some View {
        HStack(spacing: Theme.Space.tight) {
            Menu {
                ForEach(ReverbParameters.presets) { preset in
                    Button {
                        state.selectReverbPreset(preset.id)
                    } label: {
                        if preset.id == state.effects.reverbParameters.presetID {
                            Label(preset.name, systemImage: "checkmark")
                        } else {
                            Text(preset.name)
                        }
                    }
                }
            } label: {
                PresetMenuLabel(name: presetName, isOn: state.effects.reverbOn)
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .help("Пространство реверберации")
            .accessibilityLabel("Пространство реверберации")
            .accessibilityValue(presetName)

            IconButton(systemName: "slider.horizontal.3", title: detailsTitle) {
                showDetails.toggle()
            }
            .overlay(alignment: .topTrailing) {
                if state.effects.reverbParameters.isModified {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 8, height: 8)
                        .padding(Theme.Space.tight)
                        .accessibilityHidden(true)
                }
            }
            .popover(isPresented: $showDetails, arrowEdge: .bottom) {
                ReverbDetailsPopover()
                    .environment(state)
                    .preferredColorScheme(.light)
                    .presentationBackground(Theme.background)
            }
        }
    }

    private var detailsTitle: String {
        state.effects.reverbParameters.isModified ? "Настроить реверберацию, значения изменены" : "Настроить реверберацию"
    }
}

private struct PresetMenuLabel: View {
    let name: String
    let isOn: Bool

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: Theme.Space.tight) {
            Text(name)
                .font(Theme.ui(12, weight: .medium))
                .lineLimit(1)
            Spacer(minLength: 0)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 9, weight: .semibold))
        }
        .foregroundStyle(isOn ? Theme.text : Theme.muted)
        .padding(.horizontal, Theme.Space.related)
        .frame(height: 28)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isHovering ? Theme.hover : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Theme.line, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
    }
}

// MARK: - Тонкая настройка реверберации

private struct ReverbDetailsPopover: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.control) {
            Text("Реверберация")
                .font(Theme.ui(13, weight: .semibold))
                .foregroundStyle(Theme.text)

            fader("Хвост", keyPath: \.decaySeconds, range: 0.3...20, unit: "с")
            fader("Размер", keyPath: \.size)
            fader("Пауза", keyPath: \.preDelayMs, range: 0...100, unit: "мс")
            fader("Тембр", keyPath: \.tone)
            fader("Ширина", keyPath: \.width)
            fader("Движение", keyPath: \.modulation)

            OutlinePillButton(title: "Сбросить пресет", isEnabled: state.effects.reverbParameters.isModified) {
                state.resetReverbPreset()
            }
        }
        .padding(Theme.Space.group)
        .frame(width: 280)
    }

    private func fader(
        _ title: String,
        keyPath: WritableKeyPath<ReverbParameters, Float>,
        range: ClosedRange<Float> = 0...1,
        unit: String = "%"
    ) -> some View {
        let parameter = state.effects.reverbParameters[keyPath: keyPath]
        let display = unit == "%" ? parameter * 100 : parameter
        let valueText = unit == "с"
            ? String(format: "%.1f %@", display, unit)
            : "\(Int(display.rounded())) \(unit)"

        return VStack(spacing: Theme.Space.tight) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText)
                    .monospacedDigit()
            }
            .font(Theme.ui(12))
            .foregroundStyle(Theme.textSoft)

            MinimalFader(
                value: Binding(
                    get: { Double((state.effects.reverbParameters[keyPath: keyPath] - range.lowerBound) / (range.upperBound - range.lowerBound)) },
                    set: { state.updateReverbParameter(keyPath, value: range.lowerBound + Float($0) * (range.upperBound - range.lowerBound)) }
                ),
                title: title,
                isEnabled: state.effects.reverbOn
            )
        }
    }
}

// MARK: - Громкость

/// Отдельный вид, чтобы частые обновления уровня перерисовывали только полоску.
private struct OutputMeter: View {
    @Environment(AppState.self) private var state

    var body: some View {
        LevelMeterView(level: state.isReady ? state.outputLevel : 0)
    }
}

/// Плитка общей громкости: число и вертикальный ползунок.
struct MasterTile: View {
    @Environment(AppState.self) private var state

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.related) {
            Text("Громкость")
                .font(Theme.ui(13, weight: .semibold))
                .foregroundStyle(Theme.text)

            Text("\(Int((state.masterVolume * 100).rounded()))%")
                .font(Theme.display(28))
                .foregroundStyle(Theme.text)
                .monospacedDigit()

            HStack(spacing: Theme.Space.related) {
                VerticalFader(
                    value: Binding(get: { state.masterVolume }, set: { state.setMasterVolume($0) }),
                    title: "Общая громкость",
                    centerMark: false
                )
                .frame(width: 32)

                OutputMeter()
            }
            .frame(maxWidth: .infinity)
        }
        .padding(Theme.Space.control)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(shape.fill(Color.white))
        .overlay(shape.strokeBorder(Theme.line, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Громкость")
    }
}
