import Foundation

public protocol AssistantProvider: Sendable {
    var name: String { get }
    func send(_ request: ProviderRequest) async throws -> ProviderResponse
}
