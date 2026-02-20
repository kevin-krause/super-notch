import Foundation
import XCTest
@testable import SNPluginContracts
@testable import SNPermissions

final class PluginManifestValidationTests: XCTestCase {
    func testManifestRejectsInvalidPermissionDuringLoad() throws {
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let pluginDir = temp.appendingPathComponent("bad-plugin", isDirectory: true)
        try FileManager.default.createDirectory(at: pluginDir, withIntermediateDirectories: true)

        let manifestURL = pluginDir.appendingPathComponent("manifest.json")
        let manifest = """
        {
          "id": "bad-plugin",
          "name": "Bad Plugin",
          "version": "0.1.0",
          "minHostVersion": "0.1.0",
          "entryPoint": "bad-plugin",
          "permissions": ["unknown:permission"]
        }
        """
        try manifest.write(to: manifestURL, atomically: true, encoding: .utf8)

        let loader = PluginManifestLoader(pluginsRootURL: temp)

        XCTAssertThrowsError(try loader.load(pluginID: "bad-plugin", hostVersion: "0.1.0")) { error in
            XCTAssertEqual(error as? PluginManifestError, .invalidManifest(manifestURL))
        }
    }

    func testManifestRejectsHostVersionMismatch() {
        let manifest = PluginManifest(
            id: "echo-workflow",
            name: "Echo",
            version: "0.1.0",
            minHostVersion: "0.2.0",
            entryPoint: "EchoWorkflowPlugin",
            permissions: [.clipboardRead]
        )

        XCTAssertThrowsError(try manifest.validate(hostVersion: "0.1.0")) { error in
            XCTAssertEqual(
                error as? PluginManifestError,
                .incompatibleHostVersion(required: "0.2.0", current: "0.1.0")
            )
        }
    }

    func testManifestRejectsInvalidVersionFormat() {
        let manifest = PluginManifest(
            id: "echo-workflow",
            name: "Echo",
            version: "latest",
            minHostVersion: "0.1.0",
            entryPoint: "EchoWorkflowPlugin",
            permissions: [.clipboardRead]
        )

        XCTAssertThrowsError(try manifest.validate(hostVersion: "0.1.0")) { error in
            XCTAssertEqual(error as? PluginManifestError, .invalidVersion("latest"))
        }
    }
}
