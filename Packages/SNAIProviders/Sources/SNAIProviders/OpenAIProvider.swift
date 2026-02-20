import Foundation

public struct OpenAIProvider: AssistantProvider {
    public let name = "openai"

    private let apiKeyResolver: @Sendable () -> String?
    private let session: URLSession
    private let model: String
    private let endpoint: URL
    private let maxRetries: Int

    public init(
        apiKeyResolver: @escaping @Sendable () -> String? = {
            ProcessInfo.processInfo.environment["OPENAI_API_KEY"]
        },
        session: URLSession = .shared,
        model: String = "gpt-4o-mini",
        endpoint: URL = URL(string: "https://api.openai.com/v1/chat/completions")!,
        maxRetries: Int = 1
    ) {
        self.apiKeyResolver = apiKeyResolver
        self.session = session
        self.model = model
        self.endpoint = endpoint
        self.maxRetries = max(0, maxRetries)
    }

    public func send(_ request: ProviderRequest) async throws -> ProviderResponse {
        guard let apiKey = apiKeyResolver(), !apiKey.isEmpty else {
            throw AssistantProviderError.missingAPIKey
        }

        var attempt = 0
        while true {
            do {
                return try await performRequest(request, apiKey: apiKey)
            } catch let error as AssistantProviderError {
                guard shouldRetry(error: error, attempt: attempt) else {
                    throw error
                }
                attempt += 1
            } catch let error as URLError {
                let mapped = mapURL(error)
                guard shouldRetry(error: mapped, attempt: attempt) else {
                    throw mapped
                }
                attempt += 1
            } catch {
                throw AssistantProviderError.network(description: error.localizedDescription)
            }
        }
    }

    private func performRequest(_ request: ProviderRequest, apiKey: String) async throws -> ProviderResponse {
        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.timeoutInterval = 15
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let payload = ChatCompletionRequest(
            model: model,
            messages: request.messages.map { ChatCompletionRequest.Message(role: $0.role.rawValue, content: $0.content) },
            temperature: request.temperature,
            maxTokens: request.maxTokens
        )
        urlRequest.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await session.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else {
            throw AssistantProviderError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw AssistantProviderError.httpFailure(statusCode: http.statusCode, message: body)
        }

        let decoded = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content, !content.isEmpty else {
            throw AssistantProviderError.invalidResponse
        }

        return ProviderResponse(content: content, model: decoded.model)
    }

    private func mapURL(_ error: URLError) -> AssistantProviderError {
        if error.code == .timedOut {
            return .timeout
        }
        return .network(description: error.localizedDescription)
    }

    private func shouldRetry(error: AssistantProviderError, attempt: Int) -> Bool {
        guard attempt < maxRetries else {
            return false
        }

        switch error {
        case .timeout, .network:
            return true
        case let .httpFailure(statusCode, _):
            return [429, 500, 502, 503, 504].contains(statusCode)
        case .missingAPIKey, .invalidResponse:
            return false
        }
    }
}

private struct ChatCompletionRequest: Codable {
    struct Message: Codable {
        let role: String
        let content: String
    }

    let model: String
    let messages: [Message]
    let temperature: Double?
    let maxTokens: Int?

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case temperature
        case maxTokens = "max_tokens"
    }
}

private struct ChatCompletionResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            let role: String
            let content: String
        }

        let index: Int
        let message: Message
    }

    let id: String
    let model: String
    let choices: [Choice]
}
