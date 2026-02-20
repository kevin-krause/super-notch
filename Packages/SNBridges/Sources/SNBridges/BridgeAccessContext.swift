import Foundation
import SNPermissions

public struct BridgeAccessContext: Sendable, Hashable {
    public let pluginID: String
    public let declaredPermissions: Set<PluginPermission>

    public init(pluginID: String, declaredPermissions: Set<PluginPermission>) {
        self.pluginID = pluginID
        self.declaredPermissions = declaredPermissions
    }
}
