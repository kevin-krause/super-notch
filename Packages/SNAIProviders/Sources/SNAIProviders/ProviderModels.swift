import Foundation

public enum ProviderRole: String, Codable, Sendable {
    case system
    case user
    case assistant
}

public struct ProviderMessage: Codable, Equatable, Sendable {
    public let role: ProviderRole
    public let content: String

    public init(role: ProviderRole, content: String) {
        self.role = role
        self.content = content
    }
}

public struct ProviderRequest: Codable, Equatable, Sendable {
    public let messages: [ProviderMessage]
    public let temperature: Double?
    public let maxTokens: Int?

    public init(messages: [ProviderMessage], temperature: Double? = nil, maxTokens: Int? = nil) {
        self.messages = messages
        self.temperature = temperature
        self.maxTokens = maxTokens
    }
}

public struct ProviderResponse: Codable, Equatable, Sendable {
    public let content: String
    public let model: String?

    public init(content: String, model: String? = nil) {
        self.content = content
        self.model = model
    }
}
