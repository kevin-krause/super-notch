import Foundation
import OSLog
import SNPluginContracts

public actor PluginProcessHost: PluginProcessManaging {
    private final class ManagedRuntime {
        let plugin: InstalledPlugin
        var process: Process?
        var stdinHandle: FileHandle?
        var state: PluginRuntimeState = .stopped
        var restartCount: Int = 0
        var heartbeatTask: Task<Void, Never>?
        var explicitStop = false

        init(plugin: InstalledPlugin) {
            self.plugin = plugin
        }
    }

    private let logger = Logger(subsystem: "com.supernotch.host", category: "plugin")
    private let heartbeatIntervalNanoseconds: UInt64
    private let metrics: PluginHostMetricsCollector
    private var runtimes: [String: ManagedRuntime] = [:]

    public init(heartbeatIntervalSeconds: UInt64 = 5, metrics: PluginHostMetricsCollector = PluginHostMetricsCollector()) {
        self.heartbeatIntervalNanoseconds = max(1, heartbeatIntervalSeconds) * 1_000_000_000
        self.metrics = metrics
    }

    public func activate(_ plugin: InstalledPlugin) async throws {
        let pluginID = plugin.manifest.id

        if let existing = runtimes[pluginID], existing.state == .running || existing.state == .degraded {
            throw PluginHostError.pluginAlreadyRunning(pluginID)
        }

        let runtime = runtimes[pluginID] ?? ManagedRuntime(plugin: plugin)
        runtimes[pluginID] = runtime
        runtime.explicitStop = false
        runtime.state = .starting

        try launch(runtime: runtime)
        startHeartbeat(pluginID: pluginID)
    }

    public func deactivate(pluginID: String) async {
        guard let runtime = runtimes[pluginID] else {
            return
        }
        runtime.explicitStop = true
        runtime.heartbeatTask?.cancel()
        runtime.process?.terminate()
        runtime.process = nil
        runtime.stdinHandle = nil
        runtime.state = .stopped
    }

    public func send(pluginID: String, method: String, payload: JSONValue?) async throws -> IPCEnvelope {
        guard let runtime = runtimes[pluginID] else {
            throw PluginHostError.pluginNotRegistered(pluginID)
        }

        guard runtime.state != .disabled else {
            throw PluginHostError.runtimeDisabled(pluginID)
        }

        guard let stdin = runtime.stdinHandle else {
            throw PluginHostError.transportUnavailable(pluginID)
        }

        let envelope = IPCEnvelope(pluginID: pluginID, method: method, payload: payload)
        let data = try JSONEncoder().encode(envelope)

        var framedData = data
        framedData.append(0x0A)

        do {
            try stdin.write(contentsOf: framedData)
            await metrics.recordOutgoingMessage(pluginID: pluginID)
            return envelope
        } catch {
            throw PluginHostError.transportUnavailable(pluginID)
        }
    }

    public func state(pluginID: String) async -> PluginRuntimeState {
        guard let runtime = runtimes[pluginID] else {
            return .stopped
        }
        return runtime.state
    }

    private func launch(runtime: ManagedRuntime) throws {
        let pluginID = runtime.plugin.manifest.id
        let executablePath = runtime.plugin.executableURL.path
        guard FileManager.default.isExecutableFile(atPath: executablePath) else {
            runtime.state = .disabled
            throw PluginHostError.executableNotFound(executablePath)
        }

        let stdinPipe = Pipe()
        let stdoutPipe = Pipe()

        let process = Process()
        process.executableURL = runtime.plugin.executableURL
        process.standardInput = stdinPipe
        process.standardOutput = stdoutPipe
        process.standardError = stdoutPipe

        process.terminationHandler = { [pluginID] terminatedProcess in
            Task {
                await self.handleTermination(pluginID: pluginID, status: terminatedProcess.terminationStatus)
            }
        }

        do {
            try process.run()
            runtime.process = process
            runtime.stdinHandle = stdinPipe.fileHandleForWriting
            runtime.state = .running
            logger.info("Plugin \(pluginID, privacy: .public) launched")
        } catch {
            runtime.state = .disabled
            throw error
        }
    }

    private func startHeartbeat(pluginID: String) {
        guard let runtime = runtimes[pluginID] else {
            return
        }

        runtime.heartbeatTask?.cancel()
        runtime.heartbeatTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: heartbeatIntervalNanoseconds)
                await self.tickHeartbeat(pluginID: pluginID)
            }
        }
    }

    private func tickHeartbeat(pluginID: String) async {
        guard let runtime = runtimes[pluginID] else {
            return
        }

        guard !runtime.explicitStop else {
            return
        }

        guard let process = runtime.process else {
            await handleRuntimeFailure(pluginID: pluginID)
            return
        }

        if !process.isRunning {
            await handleRuntimeFailure(pluginID: pluginID)
        }
    }

    private func handleTermination(pluginID: String, status: Int32) async {
        guard let runtime = runtimes[pluginID] else {
            return
        }

        if runtime.explicitStop {
            runtime.state = .stopped
            runtime.process = nil
            runtime.stdinHandle = nil
            return
        }

        logger.error("Plugin \(pluginID, privacy: .public) terminated with status \(status)")
        await handleRuntimeFailure(pluginID: pluginID)
    }

    private func handleRuntimeFailure(pluginID: String) async {
        guard let runtime = runtimes[pluginID] else {
            return
        }

        runtime.process = nil
        runtime.stdinHandle = nil
        await metrics.recordCrash(pluginID: pluginID)

        if runtime.restartCount < 1 {
            runtime.restartCount += 1
            runtime.state = .degraded

            do {
                try launch(runtime: runtime)
                runtime.state = .running
            } catch {
                runtime.state = .disabled
            }
            return
        }

        runtime.state = .disabled
        runtime.heartbeatTask?.cancel()
    }
}
