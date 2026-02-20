import Foundation
import SNAIProviders
import SNBridges
import SNPermissions

public protocol AssistantCommandRouting: Sendable {
    func route(_ request: AssistantRequest) async -> AssistantResponse
}

public actor AssistantCommandRouter: AssistantCommandRouting {
    private let provider: any AssistantProvider
    private let clipboardBridge: any ClipboardBridge
    private let calendarBridge: any CalendarBridge
    private let metrics: any AssistantMetricsSink
    private let assistantBridgeContext: BridgeAccessContext

    public init(
        provider: any AssistantProvider,
        clipboardBridge: any ClipboardBridge,
        calendarBridge: any CalendarBridge,
        metrics: any AssistantMetricsSink = NoopAssistantMetricsSink(),
        assistantBridgeContext: BridgeAccessContext = BridgeAccessContext(
            pluginID: "assistant.core",
            declaredPermissions: [.clipboardRead, .calendarRead]
        )
    ) {
        self.provider = provider
        self.clipboardBridge = clipboardBridge
        self.calendarBridge = calendarBridge
        self.metrics = metrics
        self.assistantBridgeContext = assistantBridgeContext
    }

    public func route(_ request: AssistantRequest) async -> AssistantResponse {
        let start = Date()
        let response = await handle(request)
        let milliseconds = Date().timeIntervalSince(start) * 1_000
        let command = request.input.split(separator: " ").first.map(String.init) ?? "unknown"
        await metrics.recordLatency(command: command, milliseconds: milliseconds)
        return response
    }

    private func handle(_ request: AssistantRequest) async -> AssistantResponse {
        let input = request.input.trimmingCharacters(in: .whitespacesAndNewlines)

        if input.hasPrefix("/ask") {
            return await runAsk(input)
        }

        if input == "/summarize-clipboard" {
            return await summarizeClipboard()
        }

        if input == "/next-calendar-event" {
            return await nextCalendarEvent()
        }

        return AssistantResponse(
            text: "Unknown command. Available: /ask, /summarize-clipboard, /next-calendar-event",
            state: .fallback
        )
    }

    private func runAsk(_ input: String) async -> AssistantResponse {
        let query = input.replacingOccurrences(of: "/ask", with: "").trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return AssistantResponse(text: "Usage: /ask <question>", state: .fallback)
        }

        do {
            let providerResponse = try await provider.send(
                ProviderRequest(
                    messages: [
                        ProviderMessage(role: .system, content: "You are a concise assistant for macOS workflow help."),
                        ProviderMessage(role: .user, content: query)
                    ]
                )
            )
            return AssistantResponse(text: providerResponse.content, state: .success)
        } catch {
            return await mapProviderError(error, command: "/ask")
        }
    }

    private func summarizeClipboard() async -> AssistantResponse {
        do {
            let clipboardValue = try await clipboardBridge.readText(context: assistantBridgeContext)
            guard let clipboardValue, !clipboardValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return AssistantResponse(text: "Clipboard is empty.", state: .fallback)
            }

            let providerResponse = try await provider.send(
                ProviderRequest(
                    messages: [
                        ProviderMessage(role: .system, content: "Summarize clipboard content in 3 short bullet points."),
                        ProviderMessage(role: .user, content: clipboardValue)
                    ],
                    temperature: 0.2
                )
            )
            return AssistantResponse(text: providerResponse.content, state: .success)
        } catch let error as PermissionError {
            return AssistantResponse(
                text: "Clipboard permission denied (\(error)).",
                state: .permissionDenied
            )
        } catch {
            return await mapProviderError(error, command: "/summarize-clipboard")
        }
    }

    private func nextCalendarEvent() async -> AssistantResponse {
        do {
            guard let event = try await calendarBridge.nextEvent(context: assistantBridgeContext) else {
                return AssistantResponse(text: "No upcoming calendar events found.", state: .fallback)
            }

            let formatter = ISO8601DateFormatter()
            let startString = formatter.string(from: event.startDate)
            return AssistantResponse(
                text: "Next event: \(event.title) at \(startString)",
                state: .success
            )
        } catch let error as PermissionError {
            return AssistantResponse(
                text: "Calendar permission denied (\(error)).",
                state: .permissionDenied
            )
        } catch {
            return AssistantResponse(text: "Calendar lookup failed: \(error.localizedDescription)", state: .failure)
        }
    }

    private func mapProviderError(_ error: Error, command: String) async -> AssistantResponse {
        await metrics.incrementProviderFailure(command: command)

        if case AssistantProviderError.missingAPIKey = error {
            return AssistantResponse(
                text: "OPENAI_API_KEY is not configured. Set it in your environment and retry.",
                state: .needsConfiguration
            )
        }

        if let providerError = error as? AssistantProviderError {
            return AssistantResponse(
                text: "Provider error: \(providerError)",
                state: .failure
            )
        }

        return AssistantResponse(
            text: "Assistant request failed: \(error.localizedDescription)",
            state: .failure
        )
    }
}
