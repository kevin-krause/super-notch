import XCTest
@testable import SNAssistant
@testable import SNAIProviders
@testable import SNBridges
@testable import SNPermissions

private struct MockProvider: AssistantProvider {
    let name: String
    let handler: @Sendable (ProviderRequest) async throws -> ProviderResponse

    func send(_ request: ProviderRequest) async throws -> ProviderResponse {
        try await handler(request)
    }
}

private struct MockClipboardBridge: ClipboardBridge {
    let handler: @Sendable (BridgeAccessContext) async throws -> String?

    func readText(context: BridgeAccessContext) async throws -> String? {
        try await handler(context)
    }

    func writeText(_ text: String, context: BridgeAccessContext) async throws {
        _ = text
        _ = context
    }
}

private struct MockCalendarBridge: CalendarBridge {
    let handler: @Sendable (BridgeAccessContext) async throws -> CalendarEvent?

    func nextEvent(context: BridgeAccessContext) async throws -> CalendarEvent? {
        try await handler(context)
    }
}

final class AssistantCommandRouterTests: XCTestCase {
    func testAskRoutesToProvider() async {
        let provider = MockProvider(name: "mock") { request in
            XCTAssertEqual(request.messages.last?.content, "What is next?")
            return ProviderResponse(content: "Here is your answer.", model: "mock")
        }

        let router = AssistantCommandRouter(
            provider: provider,
            clipboardBridge: MockClipboardBridge(handler: { _ in nil }),
            calendarBridge: MockCalendarBridge(handler: { _ in nil })
        )

        let response = await router.route(AssistantRequest(input: "/ask What is next?"))
        XCTAssertEqual(response.state, .success)
        XCTAssertEqual(response.text, "Here is your answer.")
    }

    func testProviderCanBeSwappedWithoutRouterChanges() async {
        let providerA = MockProvider(name: "A") { _ in
            ProviderResponse(content: "from-A")
        }

        let providerB = MockProvider(name: "B") { _ in
            ProviderResponse(content: "from-B")
        }

        let routerA = AssistantCommandRouter(
            provider: providerA,
            clipboardBridge: MockClipboardBridge(handler: { _ in "x" }),
            calendarBridge: MockCalendarBridge(handler: { _ in nil })
        )

        let routerB = AssistantCommandRouter(
            provider: providerB,
            clipboardBridge: MockClipboardBridge(handler: { _ in "x" }),
            calendarBridge: MockCalendarBridge(handler: { _ in nil })
        )

        let responseA = await routerA.route(AssistantRequest(input: "/ask hi"))
        let responseB = await routerB.route(AssistantRequest(input: "/ask hi"))

        XCTAssertEqual(responseA.text, "from-A")
        XCTAssertEqual(responseB.text, "from-B")
    }

    func testClipboardPermissionDeniedReturnsGracefulState() async {
        let router = AssistantCommandRouter(
            provider: MockProvider(name: "mock") { _ in ProviderResponse(content: "unused") },
            clipboardBridge: MockClipboardBridge(handler: { _ in
                throw PermissionError.denied(pluginID: "assistant.core", permission: "clipboard:read")
            }),
            calendarBridge: MockCalendarBridge(handler: { _ in nil })
        )

        let response = await router.route(AssistantRequest(input: "/summarize-clipboard"))
        XCTAssertEqual(response.state, .permissionDenied)
        XCTAssertTrue(response.text.contains("Clipboard permission denied"))
    }

    func testCalendarPermissionDeniedReturnsGracefulState() async {
        let router = AssistantCommandRouter(
            provider: MockProvider(name: "mock") { _ in ProviderResponse(content: "unused") },
            clipboardBridge: MockClipboardBridge(handler: { _ in nil }),
            calendarBridge: MockCalendarBridge(handler: { _ in
                throw PermissionError.denied(pluginID: "assistant.core", permission: "calendar:read")
            })
        )

        let response = await router.route(AssistantRequest(input: "/next-calendar-event"))
        XCTAssertEqual(response.state, .permissionDenied)
        XCTAssertTrue(response.text.contains("Calendar permission denied"))
    }

    func testMissingAPIKeyReturnsActionableState() async {
        let router = AssistantCommandRouter(
            provider: MockProvider(name: "mock") { _ in
                throw AssistantProviderError.missingAPIKey
            },
            clipboardBridge: MockClipboardBridge(handler: { _ in nil }),
            calendarBridge: MockCalendarBridge(handler: { _ in nil })
        )

        let response = await router.route(AssistantRequest(input: "/ask Configure me"))
        XCTAssertEqual(response.state, .needsConfiguration)
        XCTAssertTrue(response.text.contains("OPENAI_API_KEY"))
    }
}
