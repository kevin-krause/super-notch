import AppKit
import Foundation
import SNPermissions

@MainActor
public enum PermissionPromptUI {
    public static func request(permission: PluginPermission, pluginID: String) async -> PermissionDecision {
        await withCheckedContinuation { continuation in
            let alert = NSAlert()
            alert.messageText = "Allow \(pluginID) to use \(permission.rawPermission)?"
            alert.informativeText = "You can revoke plugin permissions from settings later."
            alert.addButton(withTitle: "Allow")
            alert.addButton(withTitle: "Deny")

            let response = alert.runModal()
            continuation.resume(returning: response == .alertFirstButtonReturn ? .granted : .denied)
        }
    }
}
