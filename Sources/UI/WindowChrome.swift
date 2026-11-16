import AppKit
import SwiftUI

/// Делает заголовок окна выше, чтобы три кнопки окна встали по центру шапки,
/// а не прижались к верхнему краю.
struct WindowChrome: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        Anchor()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class Anchor: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            if window.toolbar == nil {
                window.toolbar = NSToolbar(identifier: "PianoRoomChrome")
            }
            window.toolbarStyle = .unified
            window.titlebarSeparatorStyle = .none
        }
    }
}
