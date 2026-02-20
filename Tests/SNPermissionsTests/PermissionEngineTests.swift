import XCTest
@testable import SNPermissions

private actor PromptCounter {
    private(set) var count = 0

    func increment() {
        count += 1
    }

    func value() -> Int {
        count
    }
}

private struct TestPrompt: PermissionPrompting {
    let decision: PermissionDecision
    let counter: PromptCounter

    func requestPermission(for permission: PluginPermission, pluginID: String) async -> PermissionDecision {
        _ = permission
        _ = pluginID
        await counter.increment()
        return decision
    }
}

final class PermissionEngineTests: XCTestCase {
    func testUndeclaredPermissionIsDenied() async {
        let engine = PermissionEngine(prompt: TestPrompt(decision: .granted, counter: PromptCounter()))

        do {
            try await engine.check(
                .clipboardRead,
                pluginID: "plugin.notes",
                declaredPermissions: []
            )
            XCTFail("Expected undeclared permission to throw")
        } catch let error as PermissionError {
            XCTAssertEqual(error, .undeclaredPermission(pluginID: "plugin.notes", permission: "clipboard:read"))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testDeclaredPermissionCanBeGranted() async throws {
        let counter = PromptCounter()
        let engine = PermissionEngine(prompt: TestPrompt(decision: .granted, counter: counter))

        try await engine.check(
            .calendarRead,
            pluginID: "plugin.calendar",
            declaredPermissions: [.calendarRead]
        )

        let promptCount = await counter.value()
        XCTAssertEqual(promptCount, 1)
    }

    func testDeniedPermissionIsStickyUntilRevoked() async {
        let counter = PromptCounter()
        let engine = PermissionEngine(prompt: TestPrompt(decision: .denied, counter: counter))

        for _ in 0..<2 {
            do {
                try await engine.check(
                    .notificationsWrite,
                    pluginID: "plugin.notify",
                    declaredPermissions: [.notificationsWrite]
                )
                XCTFail("Expected denied permission")
            } catch let error as PermissionError {
                XCTAssertEqual(error, .denied(pluginID: "plugin.notify", permission: "notifications:write"))
            } catch {
                XCTFail("Unexpected error: \(error)")
            }
        }

        let promptCount = await counter.value()
        XCTAssertEqual(promptCount, 1)
    }
}
