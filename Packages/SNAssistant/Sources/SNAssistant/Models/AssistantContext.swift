import Foundation

public struct AssistantContext: Equatable, Sendable {
    public let focusedAppName: String?
    public let timestamp: Date

    public init(focusedAppName: String? = nil, timestamp: Date = Date()) {
        self.focusedAppName = focusedAppName
        self.timestamp = timestamp
    }
}
