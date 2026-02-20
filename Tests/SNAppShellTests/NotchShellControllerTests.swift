import Foundation
import XCTest
@testable import SNAppShell
@testable import SNAssistant
@testable import SNPluginHost
@testable import SNPluginContracts

private struct MockAssistantRouter: AssistantCommandRouting {
    let response: AssistantResponse

    func route(_ request: AssistantRequest) async -> AssistantResponse {
        _ = request
        return response
    }
}

private actor MockHost: PluginProcessManaging {
    private var stateByPlugin: [String: PluginRuntimeState] = [:]

    func activate(_ plugin: InstalledPlugin) async throws {
        stateByPlugin[plugin.manifest.id] = .running
    }

    func deactivate(pluginID: String) async {
        stateByPlugin[pluginID] = .stopped
    }

    func send(pluginID: String, method: String, payload: JSONValue?) async throws -> IPCEnvelope {
        _ = payload
        return IPCEnvelope(pluginID: pluginID, method: method)
    }

    func state(pluginID: String) async -> PluginRuntimeState {
        stateByPlugin[pluginID, default: .stopped]
    }
}

@MainActor
private final class MockPresenter: NotchPanelPresenting {
    private(set) var isPresented = false
    private(set) var collapsedCalls = 0
    private(set) var expandedCalls = 0
    private(set) var hideCalls = 0

    func presentCollapsed() {
        collapsedCalls += 1
        isPresented = true
    }

    func presentExpanded() {
        expandedCalls += 1
        isPresented = true
    }

    func hide() {
        hideCalls += 1
        isPresented = false
    }
}

@MainActor
final class NotchShellControllerTests: XCTestCase {
    func testToggleSequenceMaintainsSinglePanelStateMachine() {
        let lifecycle = PluginLifecycleManager(
            loader: PluginManifestLoader(pluginsRootURL: FileManager.default.temporaryDirectory),
            host: MockHost(),
            hostVersion: "0.1.0"
        )

        let shell = NotchShellController(
            assistantRouter: MockAssistantRouter(response: AssistantResponse(text: "ok", state: .success)),
            pluginLifecycle: lifecycle
        )

        let presenter = MockPresenter()
        shell.attachPresenter(presenter)

        shell.togglePanel()
        XCTAssertEqual(shell.panelState, .collapsed)

        shell.togglePanel()
        XCTAssertEqual(shell.panelState, .expanded)

        shell.togglePanel()
        XCTAssertEqual(shell.panelState, .hidden)

        XCTAssertEqual(presenter.collapsedCalls, 1)
        XCTAssertEqual(presenter.expandedCalls, 1)
        XCTAssertEqual(presenter.hideCalls, 1)
    }
}
