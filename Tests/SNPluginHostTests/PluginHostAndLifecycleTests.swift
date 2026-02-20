import Foundation
import XCTest
@testable import SNPluginHost
@testable import SNPluginContracts
@testable import SNPermissions

private actor MockLifecycleHost: PluginProcessManaging {
    private var states: [String: PluginRuntimeState] = [:]

    func activate(_ plugin: InstalledPlugin) async throws {
        states[plugin.manifest.id] = .running
    }

    func deactivate(pluginID: String) async {
        states[pluginID] = .stopped
    }

    func send(pluginID: String, method: String, payload: JSONValue?) async throws -> IPCEnvelope {
        _ = payload
        if method == "suspend" {
            states[pluginID] = .suspended
        } else if method == "resume" {
            states[pluginID] = .running
        }
        return IPCEnvelope(pluginID: pluginID, method: method)
    }

    func state(pluginID: String) async -> PluginRuntimeState {
        states[pluginID, default: .stopped]
    }
}

final class PluginHostAndLifecycleTests: XCTestCase {
    func testPluginCrashLoopTransitionsToDisabled() async throws {
        let manifest = PluginManifest(
            id: "crash-plugin",
            name: "Crash Plugin",
            version: "0.1.0",
            minHostVersion: "0.1.0",
            entryPoint: "false",
            permissions: []
        )

        let plugin = InstalledPlugin(
            manifest: manifest,
            manifestURL: URL(fileURLWithPath: "/tmp/manifest.json"),
            executableURL: URL(fileURLWithPath: "/usr/bin/false")
        )

        let host = PluginProcessHost(heartbeatIntervalSeconds: 1)
        try await host.activate(plugin)

        var currentState: PluginRuntimeState = .running
        for _ in 0..<8 {
            try? await Task.sleep(nanoseconds: 300_000_000)
            currentState = await host.state(pluginID: "crash-plugin")
            if currentState == .disabled {
                break
            }
        }

        XCTAssertEqual(currentState, .disabled)
    }

    func testLifecycleInstallActivateSuspendResumeDeactivateUninstall() async throws {
        let tempRoot = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let pluginDir = tempRoot.appendingPathComponent("echo-workflow", isDirectory: true)
        try FileManager.default.createDirectory(at: pluginDir, withIntermediateDirectories: true)

        let entryPointURL = pluginDir.appendingPathComponent("echo-workflow.sh")
        try "#!/bin/sh\nwhile true; do sleep 1; done\n".write(to: entryPointURL, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: entryPointURL.path)

        let manifestURL = pluginDir.appendingPathComponent("manifest.json")
        let manifest = """
        {
          "id": "echo-workflow",
          "name": "Echo Workflow",
          "version": "0.1.0",
          "minHostVersion": "0.1.0",
          "entryPoint": "echo-workflow.sh",
          "permissions": ["clipboard:read"]
        }
        """
        try manifest.write(to: manifestURL, atomically: true, encoding: .utf8)

        let loader = PluginManifestLoader(pluginsRootURL: tempRoot)
        let lifecycle = PluginLifecycleManager(loader: loader, host: MockLifecycleHost(), hostVersion: "0.1.0")

        let installed = try await lifecycle.install(pluginID: "echo-workflow")
        XCTAssertEqual(installed, .installed)

        let loaded = try await lifecycle.load(pluginID: "echo-workflow")
        XCTAssertEqual(loaded, .loaded)

        let activated = try await lifecycle.activate(pluginID: "echo-workflow")
        XCTAssertEqual(activated, .running)

        let suspended = try await lifecycle.suspend(pluginID: "echo-workflow")
        XCTAssertEqual(suspended, .suspended)

        let resumed = try await lifecycle.resume(pluginID: "echo-workflow")
        XCTAssertEqual(resumed, .running)

        let deactivated = await lifecycle.deactivate(pluginID: "echo-workflow")
        XCTAssertEqual(deactivated, .deactivated)

        let uninstalled = await lifecycle.uninstall(pluginID: "echo-workflow")
        XCTAssertEqual(uninstalled, .uninstalled)
    }
}
