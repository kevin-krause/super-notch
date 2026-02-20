import Foundation
import SNPermissions
import UserNotifications

public protocol NotificationBridge: Sendable {
    func post(title: String, body: String, context: BridgeAccessContext) async throws
}

public actor DefaultNotificationBridge: NotificationBridge {
    private let permissionEngine: PermissionEngine
    private let center: UNUserNotificationCenter

    public init(permissionEngine: PermissionEngine, center: UNUserNotificationCenter = .current()) {
        self.permissionEngine = permissionEngine
        self.center = center
    }

    public func post(title: String, body: String, context: BridgeAccessContext) async throws {
        try await permissionEngine.check(
            .notificationsWrite,
            pluginID: context.pluginID,
            declaredPermissions: context.declaredPermissions
        )

        let authorized = try await requestAuthorizationIfNeeded()
        guard authorized else {
            throw BridgeError.unavailable("Notification authorization denied")
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            center.add(request) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    private func requestAuthorizationIfNeeded() async throws -> Bool {
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
            return true
        }

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
            center.requestAuthorization(options: [.badge, .alert, .sound]) { granted, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: granted)
                }
            }
        }
    }
}

public actor RecordingNotificationBridge: NotificationBridge {
    public private(set) var notifications: [(title: String, body: String)] = []

    public init() {}

    public func post(title: String, body: String, context _: BridgeAccessContext) async throws {
        notifications.append((title, body))
    }
}
