import Foundation

public protocol PermissionPrompting: Sendable {
    func requestPermission(for permission: PluginPermission, pluginID: String) async -> PermissionDecision
}

public struct DefaultPermissionPrompter: PermissionPrompting {
    private let handler: @Sendable (PluginPermission, String) async -> PermissionDecision

    public init(handler: @escaping @Sendable (PluginPermission, String) async -> PermissionDecision = { _, _ in .denied }) {
        self.handler = handler
    }

    public func requestPermission(for permission: PluginPermission, pluginID: String) async -> PermissionDecision {
        await handler(permission, pluginID)
    }
}

public enum PermissionError: Error, Equatable, Sendable {
    case undeclaredPermission(pluginID: String, permission: String)
    case denied(pluginID: String, permission: String)
}

public actor PermissionEngine {
    private let store: PermissionStore
    private let prompt: any PermissionPrompting

    public init(store: PermissionStore = PermissionStore(), prompt: any PermissionPrompting = DefaultPermissionPrompter()) {
        self.store = store
        self.prompt = prompt
    }

    public func check(
        _ permission: PluginPermission,
        pluginID: String,
        declaredPermissions: Set<PluginPermission>
    ) async throws {
        guard declaredPermissions.contains(permission) else {
            throw PermissionError.undeclaredPermission(pluginID: pluginID, permission: permission.rawPermission)
        }

        if let existing = await store.decision(for: permission, pluginID: pluginID) {
            if existing == .granted {
                return
            }
            throw PermissionError.denied(pluginID: pluginID, permission: permission.rawPermission)
        }

        let decision = await prompt.requestPermission(for: permission, pluginID: pluginID)
        await store.set(decision, for: permission, pluginID: pluginID)

        guard decision == .granted else {
            throw PermissionError.denied(pluginID: pluginID, permission: permission.rawPermission)
        }
    }

    public func revoke(_ permission: PluginPermission, pluginID: String) async {
        await store.revoke(permission, pluginID: pluginID)
    }

    public func revokeAll(pluginID: String) async {
        await store.revokeAll(pluginID: pluginID)
    }
}
