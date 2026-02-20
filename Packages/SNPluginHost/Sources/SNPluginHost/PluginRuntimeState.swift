import Foundation
import SNPluginContracts

public enum PluginRuntimeState: String, Equatable, Sendable {
    case stopped
    case starting
    case running
    case suspended
    case degraded
    case disabled
}

public enum PluginHostError: Error, Equatable, Sendable {
    case pluginNotRegistered(String)
    case pluginAlreadyRunning(String)
    case executableNotFound(String)
    case transportUnavailable(String)
    case runtimeDisabled(String)
    case invalidTransition
}

public protocol PluginProcessManaging: Sendable {
    func activate(_ plugin: InstalledPlugin) async throws
    func deactivate(pluginID: String) async
    func send(pluginID: String, method: String, payload: JSONValue?) async throws -> IPCEnvelope
    func state(pluginID: String) async -> PluginRuntimeState
}
