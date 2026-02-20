import Foundation
import SNPermissions

public struct PluginManifest: Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let version: String
    public let minHostVersion: String
    public let entryPoint: String
    public let permissions: [PluginPermission]

    public init(
        id: String,
        name: String,
        version: String,
        minHostVersion: String,
        entryPoint: String,
        permissions: [PluginPermission]
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.minHostVersion = minHostVersion
        self.entryPoint = entryPoint
        self.permissions = permissions
    }

    public func validate(hostVersion: String) throws {
        guard id.range(of: "^[a-z0-9.-]+$", options: .regularExpression) != nil else {
            throw PluginManifestError.invalidPluginID(id)
        }

        guard Self.isSemver(version) else {
            throw PluginManifestError.invalidVersion(version)
        }

        guard Self.isSemver(minHostVersion) else {
            throw PluginManifestError.invalidHostVersion(minHostVersion)
        }

        guard !entryPoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw PluginManifestError.invalidEntryPoint
        }

        guard Self.isHostCompatible(minimum: minHostVersion, current: hostVersion) else {
            throw PluginManifestError.incompatibleHostVersion(required: minHostVersion, current: hostVersion)
        }
    }

    static func isSemver(_ value: String) -> Bool {
        value.range(of: "^[0-9]+\\.[0-9]+\\.[0-9]+$", options: .regularExpression) != nil
    }

    static func isHostCompatible(minimum: String, current: String) -> Bool {
        compareSemver(current, minimum) != .orderedAscending
    }

    static func compareSemver(_ lhs: String, _ rhs: String) -> ComparisonResult {
        let left = lhs.split(separator: ".").compactMap { Int($0) }
        let right = rhs.split(separator: ".").compactMap { Int($0) }
        for index in 0..<max(left.count, right.count) {
            let a = index < left.count ? left[index] : 0
            let b = index < right.count ? right[index] : 0
            if a < b {
                return .orderedAscending
            }
            if a > b {
                return .orderedDescending
            }
        }
        return .orderedSame
    }
}

public enum PluginManifestError: Error, Equatable, Sendable {
    case missingManifest(URL)
    case invalidManifest(URL)
    case invalidPluginID(String)
    case invalidVersion(String)
    case invalidHostVersion(String)
    case invalidEntryPoint
    case incompatibleHostVersion(required: String, current: String)
}
