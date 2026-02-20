import Foundation

public enum PermissionDecision: String, Sendable {
    case granted
    case denied
}

public actor PermissionStore {
    private var decisionsByPlugin: [String: [PluginPermission: PermissionDecision]] = [:]

    public init() {}

    public func decision(for permission: PluginPermission, pluginID: String) -> PermissionDecision? {
        decisionsByPlugin[pluginID]?[permission]
    }

    public func set(_ decision: PermissionDecision, for permission: PluginPermission, pluginID: String) {
        var pluginDecisions = decisionsByPlugin[pluginID, default: [:]]
        pluginDecisions[permission] = decision
        decisionsByPlugin[pluginID] = pluginDecisions
    }

    public func revoke(_ permission: PluginPermission, pluginID: String) {
        guard var pluginDecisions = decisionsByPlugin[pluginID] else {
            return
        }
        pluginDecisions[permission] = nil
        decisionsByPlugin[pluginID] = pluginDecisions
    }

    public func revokeAll(pluginID: String) {
        decisionsByPlugin[pluginID] = [:]
    }
}
