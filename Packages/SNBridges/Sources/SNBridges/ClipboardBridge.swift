import AppKit
import Foundation
import SNPermissions

public protocol ClipboardBridge: Sendable {
    func readText(context: BridgeAccessContext) async throws -> String?
    func writeText(_ text: String, context: BridgeAccessContext) async throws
}

public actor DefaultClipboardBridge: ClipboardBridge {
    private let permissionEngine: PermissionEngine

    public init(permissionEngine: PermissionEngine) {
        self.permissionEngine = permissionEngine
    }

    public func readText(context: BridgeAccessContext) async throws -> String? {
        try await permissionEngine.check(
            .clipboardRead,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )

        return await MainActor.run {
            NSPasteboard.general.string(forType: .string)
        }
    }

    public func writeText(_ text: String, context: BridgeAccessContext) async throws {
        try await permissionEngine.check(
            .clipboardReadWrite,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )

        await MainActor.run {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        }
    }
}

public struct InMemoryClipboardBridge: ClipboardBridge {
    private let storage: InMemoryClipboardStorage
    private let permissionEngine: PermissionEngine

    public init(
        initialText: String? = nil,
        permissionEngine: PermissionEngine = PermissionEngine(
            prompt: DefaultPermissionPrompter { _, _ in .granted }
        )
    ) {
        self.storage = InMemoryClipboardStorage(text: initialText)
        self.permissionEngine = permissionEngine
    }

    public func readText(context: BridgeAccessContext) async throws -> String? {
        try await permissionEngine.check(
            .clipboardRead,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )
        return await storage.read()
    }

    public func writeText(_ text: String, context: BridgeAccessContext) async throws {
        try await permissionEngine.check(
            .clipboardReadWrite,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )
        await storage.write(text)
    }

    public func rawText() async -> String? {
        await storage.read()
    }
}

actor InMemoryClipboardStorage {
    private var text: String?

    init(text: String?) {
        self.text = text
    }

    func read() -> String? {
        text
    }

    func write(_ value: String) {
        text = value
    }
}
