import Foundation
import SNPluginContracts

public enum PluginLifecycleState: String, Equatable, Sendable {
    case notInstalled
    case installed
    case loaded
    case activating
    case running
    case suspended
    case deactivated
    case uninstalled
    case degraded
    case disabled
}

public actor PluginLifecycleManager {
    private let loader: PluginManifestLoader
    private let host: any PluginProcessManaging
    private let hostVersion: String

    private var installedPlugins: [String: InstalledPlugin] = [:]
    private var states: [String: PluginLifecycleState] = [:]

    public init(
        loader: PluginManifestLoader,
        host: any PluginProcessManaging,
        hostVersion: String
    ) {
        self.loader = loader
        self.host = host
        self.hostVersion = hostVersion
    }

    @discardableResult
    public func install(pluginID: String) throws -> PluginLifecycleState {
        let plugin = try loader.load(pluginID: pluginID, hostVersion: hostVersion)
        installedPlugins[pluginID] = plugin
        states[pluginID] = .installed
        return .installed
    }

    @discardableResult
    public func load(pluginID: String) throws -> PluginLifecycleState {
        guard installedPlugins[pluginID] != nil else {
            _ = try install(pluginID: pluginID)
            return .loaded
        }

        states[pluginID] = .loaded
        return .loaded
    }

    @discardableResult
    public func activate(pluginID: String) async throws -> PluginLifecycleState {
        if states[pluginID] == nil {
            _ = try install(pluginID: pluginID)
        }

        guard let plugin = installedPlugins[pluginID] else {
            throw PluginHostError.pluginNotRegistered(pluginID)
        }

        states[pluginID] = .activating
        try await host.activate(plugin)

        let runtimeState = await host.state(pluginID: pluginID)
        switch runtimeState {
        case .running:
            states[pluginID] = .running
            return .running
        case .degraded:
            states[pluginID] = .degraded
            return .degraded
        case .disabled:
            states[pluginID] = .disabled
            return .disabled
        case .suspended:
            states[pluginID] = .suspended
            return .suspended
        case .starting, .stopped:
            states[pluginID] = .deactivated
            return .deactivated
        }
    }

    @discardableResult
    public func suspend(pluginID: String) async throws -> PluginLifecycleState {
        _ = try await host.send(pluginID: pluginID, method: "suspend", payload: nil)
        states[pluginID] = .suspended
        return .suspended
    }

    @discardableResult
    public func resume(pluginID: String) async throws -> PluginLifecycleState {
        _ = try await host.send(pluginID: pluginID, method: "resume", payload: nil)
        states[pluginID] = .running
        return .running
    }

    @discardableResult
    public func deactivate(pluginID: String) async -> PluginLifecycleState {
        await host.deactivate(pluginID: pluginID)
        states[pluginID] = .deactivated
        return .deactivated
    }

    @discardableResult
    public func uninstall(pluginID: String) async -> PluginLifecycleState {
        await host.deactivate(pluginID: pluginID)
        installedPlugins[pluginID] = nil
        states[pluginID] = .uninstalled
        return .uninstalled
    }

    public func state(pluginID: String) -> PluginLifecycleState {
        states[pluginID] ?? .notInstalled
    }
}
