import Foundation
import SNAssistant
import SNPluginHost

public enum NotchPanelState: Equatable {
    case hidden
    case collapsed
    case expanded
}

@MainActor
public protocol NotchPanelPresenting: AnyObject {
    var isPresented: Bool { get }
    func presentCollapsed()
    func presentExpanded()
    func hide()
}

@MainActor
public final class NotchShellController: ObservableObject {
    @Published public private(set) var panelState: NotchPanelState = .hidden
    @Published public private(set) var lastResponse: AssistantResponse?
    @Published public private(set) var isWorking = false

    private let assistantRouter: any AssistantCommandRouting
    private let pluginLifecycle: PluginLifecycleManager
    private weak var panelPresenter: (any NotchPanelPresenting)?

    public init(
        assistantRouter: any AssistantCommandRouting,
        pluginLifecycle: PluginLifecycleManager
    ) {
        self.assistantRouter = assistantRouter
        self.pluginLifecycle = pluginLifecycle
    }

    public func attachPresenter(_ presenter: any NotchPanelPresenting) {
        self.panelPresenter = presenter
    }

    public func togglePanel() {
        guard let presenter = panelPresenter else {
            return
        }

        switch panelState {
        case .hidden:
            presenter.presentCollapsed()
            panelState = .collapsed
        case .collapsed:
            presenter.presentExpanded()
            panelState = .expanded
        case .expanded:
            presenter.hide()
            panelState = .hidden
        }
    }

    public func openExpanded() {
        guard let presenter = panelPresenter else {
            return
        }
        presenter.presentExpanded()
        panelState = .expanded
    }

    public func submitCommand(_ command: String) {
        let trimmed = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return
        }

        isWorking = true
        Task {
            let response = await assistantRouter.route(AssistantRequest(input: trimmed))
            await MainActor.run {
                self.lastResponse = response
                self.isWorking = false
                self.openExpanded()
            }
        }
    }

    public func bootstrapPlugins(pluginIDs: [String]) {
        Task {
            for pluginID in pluginIDs {
                _ = try? await pluginLifecycle.activate(pluginID: pluginID)
            }
        }
    }

    public func panelStatusSummary() -> String {
        switch panelState {
        case .hidden:
            return "Assistant hidden"
        case .collapsed:
            return "Assistant collapsed"
        case .expanded:
            return "Assistant expanded"
        }
    }
}
