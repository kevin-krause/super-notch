import Foundation
import SNAssistant
import SNAIProviders
import SNBridges
import SNPermissions
import SNPluginContracts
import SNPluginHost

@MainActor
public final class SuperNotchAppModel: ObservableObject {
    public let shellController: NotchShellController

    private var hotkeyMonitor: HotkeyMonitor?
    private var panelPresenter: NotchPanelPresenter?

    public init(shellController: NotchShellController) {
        self.shellController = shellController
    }

    public func start() {
        guard panelPresenter == nil else {
            return
        }

        let presenter = NotchPanelPresenter(controller: shellController)
        shellController.attachPresenter(presenter)
        panelPresenter = presenter

        let monitor = HotkeyMonitor { [weak shellController] in
            shellController?.togglePanel()
        }
        hotkeyMonitor = monitor
        monitor.start()

        shellController.bootstrapPlugins(pluginIDs: ["echo-workflow"])
    }
}

public enum AppEnvironment {
    @MainActor
    public static func makeAppModel() -> SuperNotchAppModel {
        let permissionEngine = PermissionEngine(
            prompt: DefaultPermissionPrompter { permission, pluginID in
                if pluginID == "assistant.core" {
                    return .granted
                }
                return await PermissionPromptUI.request(permission: permission, pluginID: pluginID)
            }
        )

        let clipboardBridge = DefaultClipboardBridge(permissionEngine: permissionEngine)
        let calendarBridge = DefaultCalendarBridge(
            permissionEngine: permissionEngine,
            eventProvider: StubCalendarProvider()
        )

        let assistant = AssistantCommandRouter(
            provider: OpenAIProvider(),
            clipboardBridge: clipboardBridge,
            calendarBridge: calendarBridge,
            metrics: AssistantMetricsCollector()
        )

        let loader = PluginManifestLoader()
        let host = PluginProcessHost()
        let lifecycle = PluginLifecycleManager(loader: loader, host: host, hostVersion: "0.1.0")

        let shellController = NotchShellController(
            assistantRouter: assistant,
            pluginLifecycle: lifecycle
        )

        return SuperNotchAppModel(shellController: shellController)
    }
}
