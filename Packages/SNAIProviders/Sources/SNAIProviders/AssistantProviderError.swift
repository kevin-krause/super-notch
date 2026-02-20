import Foundation

public enum AssistantProviderError: Error, Equatable, Sendable {
    case missingAPIKey
    case timeout
    case network(description: String)
    case httpFailure(statusCode: Int, message: String)
    case invalidResponse
}
