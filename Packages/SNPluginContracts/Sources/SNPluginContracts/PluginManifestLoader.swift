import Foundation

public struct InstalledPlugin: Equatable, Sendable {
    public let manifest: PluginManifest
    public let manifestURL: URL
    public let executableURL: URL

    public init(manifest: PluginManifest, manifestURL: URL, executableURL: URL) {
        self.manifest = manifest
        self.manifestURL = manifestURL
        self.executableURL = executableURL
    }
}

public struct PluginManifestLoader {
    public let pluginsRootURL: URL
    private let fileManager: FileManager

    public init(
        pluginsRootURL: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/SuperNotch/Plugins", isDirectory: true),
        fileManager: FileManager = .default
    ) {
        self.pluginsRootURL = pluginsRootURL
        self.fileManager = fileManager
    }

    public func discover(hostVersion: String) throws -> [InstalledPlugin] {
        guard fileManager.fileExists(atPath: pluginsRootURL.path) else {
            return []
        }

        let entries = try fileManager.contentsOfDirectory(
            at: pluginsRootURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )

        var plugins: [InstalledPlugin] = []
        for entry in entries {
            guard try entry.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true else {
                continue
            }
            let plugin = try load(pluginDirectoryURL: entry, hostVersion: hostVersion)
            plugins.append(plugin)
        }

        return plugins.sorted { $0.manifest.id < $1.manifest.id }
    }

    public func load(pluginID: String, hostVersion: String) throws -> InstalledPlugin {
        let pluginDirectory = pluginsRootURL.appendingPathComponent(pluginID, isDirectory: true)
        return try load(pluginDirectoryURL: pluginDirectory, hostVersion: hostVersion)
    }

    private func load(pluginDirectoryURL: URL, hostVersion: String) throws -> InstalledPlugin {
        let manifestURL = pluginDirectoryURL.appendingPathComponent("manifest.json")
        guard fileManager.fileExists(atPath: manifestURL.path) else {
            throw PluginManifestError.missingManifest(manifestURL)
        }

        let data = try Data(contentsOf: manifestURL)
        let manifest: PluginManifest
        do {
            manifest = try JSONDecoder().decode(PluginManifest.self, from: data)
        } catch {
            throw PluginManifestError.invalidManifest(manifestURL)
        }

        try manifest.validate(hostVersion: hostVersion)

        let executableURL = pluginDirectoryURL.appendingPathComponent(manifest.entryPoint)
        return InstalledPlugin(manifest: manifest, manifestURL: manifestURL, executableURL: executableURL)
    }
}
