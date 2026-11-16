import SwiftUI

struct TopBar: View {
    @Environment(AppState.self) private var state
    @Environment(\.openSettings) private var openSettings

    /// Шапка сливается с заголовком окна: слева место под три кнопки окна.
    private static let windowButtonsInset: CGFloat = 96

    var body: some View {
        HStack(spacing: Theme.Space.group) {
            Wordmark(size: 16)
            Spacer(minLength: Theme.Space.group)
            connectionStatus
            Spacer(minLength: Theme.Space.group)
            controls
        }
        .background(WindowChrome())
        .padding(.leading, Self.windowButtonsInset)
        .padding(.trailing, Theme.Layout.horizontalInset)
        .frame(height: Theme.Layout.headerHeight)
        .background {
            // Окно двигается за пустое место шапки, а кнопки остаются кнопками.
            Theme.background
                .gesture(WindowDragGesture())
                .simultaneousGesture(
                    TapGesture(count: 2).onEnded {
                        NSApp.keyWindow?.zoom(nil)
                    }
                )
        }
        .overlay(alignment: .bottom) {
            Hairline()
        }
    }

    // MARK: - Статус

    private var connectionStatus: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(state.pianoConnected ? Theme.success : Theme.mutedSoft)
                .frame(width: 7, height: 7)
                .overlay {
                    if state.pianoConnected {
                        Circle()
                            .strokeBorder(Theme.success.opacity(0.18), lineWidth: 4)
                    }
                }

            if state.pianoConnected {
                Text("Grace CP-250")
                    .font(Theme.ui(12.5, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Text("подключено")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
            } else {
                Text("Пианино не подключено")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    // MARK: - Управление

    private var controls: some View {
        HStack(spacing: 2) {
            outputMenu
            localSoundControl
            Rectangle()
                .fill(Theme.line)
                .frame(width: 1, height: 18)
                .padding(.horizontal, 6)
            IconButton(systemName: "stop.circle", title: "Выключить все ноты") {
                state.panic()
            }
            IconButton(systemName: "gearshape", title: "Настройки") {
                openSettings()
            }
        }
        .fixedSize()
    }

    private var outputMenu: some View {
        Menu {
            ForEach(state.audioOutputs) { device in
                Button {
                    state.selectOutput(device)
                } label: {
                    if device.id == state.selectedOutputID {
                        Label(device.name, systemImage: "checkmark")
                    } else {
                        Text(device.name)
                    }
                }
            }
            Divider()
            Button("Обновить список") {
                state.refreshAudioDevices()
            }
        } label: {
            DeviceMenuLabel(name: state.outputDeviceName)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Аудиовыход")
    }

    private var localSoundControl: some View {
        LocalSoundToggle(
            isOn: !state.localSoundMuted,
            isEnabled: state.pianoConnected
        ) {
            state.toggleLocalSound()
        }
    }
}

// MARK: - Подпись аудиовыхода

private struct DeviceMenuLabel: View {
    let name: String

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "speaker.wave.2")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Theme.muted)

            (Text("Выход: ").font(Theme.ui(12)).foregroundStyle(Theme.muted)
                + Text(name).font(Theme.ui(12, weight: .medium)).foregroundStyle(Theme.text))
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: 220, alignment: .leading)

            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, 8)
        .frame(height: 32)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isHovering ? Theme.hover : Color.clear)
        )
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
    }
}

// MARK: - Родной звук пианино

private struct LocalSoundToggle: View {
    let isOn: Bool
    let isEnabled: Bool
    let action: () -> Void

    @State private var isHovering = false

    private var stateText: String {
        guard isEnabled else { return "нужно пианино" }
        return isOn ? "вкл" : "выкл"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text("Родной звук пианино")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.textSoft)
                    .lineLimit(1)
                if isEnabled {
                    PillSwitch(isOn: isOn)
                }
                Text(stateText)
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            .padding(.horizontal, 8)
            .frame(height: 32)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isHovering && isEnabled ? Theme.hover : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .disabled(!isEnabled)
        .help(isEnabled ? "Родной звук цифрового пианино: включить или выключить" : "Подключите пианино, чтобы управлять его родным звуком")
        .accessibilityLabel("Родной звук пианино")
        .accessibilityValue(stateText)
    }
}
