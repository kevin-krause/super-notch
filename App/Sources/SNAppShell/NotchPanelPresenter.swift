import AppKit
import Foundation
import SwiftUI

@MainActor
public final class NotchPanelPresenter: NSObject, NotchPanelPresenting {
    private let controller: NotchShellController
    private var panel: NSPanel?

    public var isPresented: Bool {
        panel?.isVisible == true
    }

    public init(controller: NotchShellController) {
        self.controller = controller
    }

    public func presentCollapsed() {
        ensurePanel()
        resize(width: 280, height: 38)
        panel?.orderFrontRegardless()
    }

    public func presentExpanded() {
        ensurePanel()
        resize(width: 520, height: 340)
        panel?.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: true)
    }

    public func hide() {
        panel?.orderOut(nil)
    }

    private func ensurePanel() {
        if panel != nil {
            return
        }

        let initialRect = NSRect(x: 0, y: 0, width: 280, height: 38)
        let panel = NSPanel(
            contentRect: initialRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = NSColor.clear
        panel.hasShadow = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = NSHostingView(rootView: NotchPanelView(controller: controller))

        self.panel = panel
        centerAtTop()
    }

    private func resize(width: CGFloat, height: CGFloat) {
        guard let panel else {
            return
        }

        var frame = panel.frame
        frame.size = NSSize(width: width, height: height)

        if let screen = NSScreen.main {
            frame.origin.x = (screen.frame.width - width) / 2
            frame.origin.y = screen.frame.maxY - height - 6
        }

        panel.setFrame(frame, display: true, animate: true)
    }

    private func centerAtTop() {
        resize(width: 280, height: 38)
    }
}

private struct NotchPanelView: View {
    @ObservedObject var controller: NotchShellController
    @State private var commandInput = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.white)
                TextField("/ask, /summarize-clipboard, /next-calendar-event", text: $commandInput)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        submit()
                    }
                Button("Run") {
                    submit()
                }
            }

            if controller.panelState == .expanded {
                if controller.isWorking {
                    Text("Working...")
                        .foregroundStyle(.white.opacity(0.9))
                } else {
                    Text(controller.lastResponse?.text ?? "Enter a command to begin.")
                        .foregroundStyle(.white.opacity(0.95))
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.82))
        )
    }

    private func submit() {
        let value = commandInput
        commandInput = ""
        controller.submitCommand(value)
    }
}
