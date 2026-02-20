import AppKit
import SNAppShell

@MainActor
final class SuperNotchAppDelegate: NSObject, NSApplicationDelegate {
    private var appModel: SuperNotchAppModel?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        _ = notification

        print("[SuperNotch] applicationDidFinishLaunching")

        let model = AppEnvironment.makeAppModel()
        model.start()
        appModel = model

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let image = NSImage(systemSymbolName: "rectangle.topthird.inset.filled", accessibilityDescription: "SuperNotch") {
            item.button?.image = image
            item.button?.imagePosition = .imageLeading
            item.button?.title = " SN"
        } else {
            item.button?.title = "SN"
        }

        let menu = NSMenu()

        let toggle = NSMenuItem(
            title: "Toggle Assistant",
            action: #selector(toggleAssistant),
            keyEquivalent: ""
        )
        toggle.target = self
        menu.addItem(toggle)

        let expand = NSMenuItem(
            title: "Expand Assistant",
            action: #selector(expandAssistant),
            keyEquivalent: ""
        )
        expand.target = self
        menu.addItem(expand)

        menu.addItem(.separator())

        let quit = NSMenuItem(
            title: "Quit SuperNotch",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quit.target = self
        menu.addItem(quit)

        item.menu = menu
        statusItem = item

        print("[SuperNotch] status item ready")
    }

    @MainActor
    @objc private func toggleAssistant() {
        appModel?.shellController.togglePanel()
    }

    @MainActor
    @objc private func expandAssistant() {
        appModel?.shellController.openExpanded()
    }

    @MainActor
    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = SuperNotchAppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
