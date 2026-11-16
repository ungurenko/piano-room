import SwiftUI

/// Строка между педалями и клавиатурой: какой звук выбран, какой аккорд и какие ноты звучат,
/// нажата ли педаль и как быстро отвечает звук. Три вида: обычный, загрузка, пианино не найдено.
struct PlayStrip: View {
    @Environment(AppState.self) private var state

    private static let maxVisibleNotes = 8

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
    }

    var body: some View {
        HStack(spacing: Theme.Space.group) {
            soundBlock

            Rectangle()
                .fill(Theme.line)
                .frame(width: 1, height: 24)

            middle
                .frame(maxWidth: .infinity, alignment: .leading)

            if state.sustainDown {
                PedalPill()
            }

            Text("Отклик ≈ \(max(1, Int(state.latencyMilliseconds.rounded()))) мс")
                .font(Theme.ui(12))
                .foregroundStyle(Theme.muted)
                .fixedSize()
                .help("\(state.sampleRateLabel), буфер \(state.bufferFrames) кадров")
        }
        .padding(.horizontal, Theme.Space.group)
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Layout.playStripHeight)
        .background(shape.fill(Theme.hover))
    }

    // MARK: - Название звука

    private var soundBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(state.loadingInstrumentName ?? state.currentInstrument.name)
                .font(Theme.ui(14, weight: .semibold))
                .foregroundStyle(Theme.text)
                .lineLimit(1)
                .truncationMode(.tail)
            Text(state.loadingInstrumentName == nil ? state.currentInstrument.subtitle : " ")
                .font(Theme.ui(12))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .frame(width: 216, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Середина

    @ViewBuilder
    private var middle: some View {
        if let loading = state.loadingInstrumentName {
            HStack(spacing: Theme.Space.related) {
                ProgressView()
                    .controlSize(.small)
                Text("Загружаем «\(loading)»…")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
            }
        } else if !state.runningNotes.isEmpty {
            playing
        } else if !state.pianoConnected {
            offline
        } else {
            Text("Здесь появятся аккорд и ноты")
                .font(Theme.ui(12))
                .foregroundStyle(Theme.muted)
        }
    }

    private var playing: some View {
        let notes = state.runningNotes.sorted()
        let chord = ChordDetector.name(for: state.runningNotes)
        let visible = notes.prefix(Self.maxVisibleNotes)
        let hidden = notes.count - visible.count

        return HStack(spacing: Theme.Space.group) {
            Text(chord ?? "")
                .font(Theme.display(24))
                .foregroundStyle(Theme.text)
                .lineLimit(1)
                .frame(minWidth: 96, alignment: .leading)

            HStack(spacing: Theme.Space.related) {
                ForEach(visible, id: \.self) { note in
                    Text(NoteLabel.text(note))
                        .font(Theme.ui(14, weight: .medium))
                        .foregroundStyle(Theme.text)
                }
                if hidden > 0 {
                    Text("+\(hidden)")
                        .font(Theme.ui(12))
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(playingDescription(chord: chord, notes: visible))
    }

    private func playingDescription(chord: String?, notes: some Collection<UInt8>) -> String {
        let list = notes.map { NoteLabel.text($0) }.joined(separator: ", ")
        guard let chord else { return "Звучат ноты: \(list)" }
        return "Аккорд \(chord). Ноты: \(list)"
    }

    private var offline: some View {
        HStack(spacing: Theme.Space.control) {
            Text("Пианино не найдено")
                .font(Theme.ui(12))
                .foregroundStyle(Theme.muted)

            OutlinePillButton(title: "Проверить звук", systemImage: "play.fill") {
                state.noteFromScreen(60, velocity: 100)
            }
            .disabled(!state.isReady)

            OutlinePillButton(title: "Обновить список") {
                state.refreshAudioDevices()
            }
        }
    }
}

// MARK: - Педаль

private struct PedalPill: View {
    var body: some View {
        Text("Педаль")
            .font(Theme.ui(12, weight: .medium))
            .foregroundStyle(Theme.textSoft)
            .padding(.horizontal, Theme.Space.related)
            .frame(height: 24)
            .background(Capsule().fill(Color.white))
            .overlay(Capsule().strokeBorder(Theme.line, lineWidth: 1))
            .fixedSize()
            .accessibilityLabel("Педаль нажата")
    }
}
