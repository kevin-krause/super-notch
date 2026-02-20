import Foundation

public enum AssistantResponseState: String, Equatable, Sendable {
    case success
    case fallback
    case needsConfiguration
    case permissionDenied
    case failure
}

public struct AssistantResponse: Equatable, Sendable {
    public let text: String
    public let state: AssistantResponseState

    public init(text: String, state: AssistantResponseState) {
        self.text = text
        self.state = state
    }
}
