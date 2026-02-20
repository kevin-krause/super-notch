import Foundation

public struct AssistantRequest: Equatable, Sendable {
    public let input: String
    public let context: AssistantContext

    public init(input: String, context: AssistantContext = AssistantContext()) {
        self.input = input
        self.context = context
    }
}
