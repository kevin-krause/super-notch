import Foundation

public protocol AssistantMetricsSink: Sendable {
    func recordLatency(command: String, milliseconds: Double) async
    func incrementProviderFailure(command: String) async
}

public actor AssistantMetricsCollector: AssistantMetricsSink {
    public private(set) var latenciesByCommand: [String: [Double]] = [:]
    public private(set) var providerFailuresByCommand: [String: Int] = [:]

    public init() {}

    public func recordLatency(command: String, milliseconds: Double) async {
        var samples = latenciesByCommand[command, default: []]
        samples.append(milliseconds)
        latenciesByCommand[command] = samples
    }

    public func incrementProviderFailure(command: String) async {
        providerFailuresByCommand[command, default: 0] += 1
    }
}

public struct NoopAssistantMetricsSink: AssistantMetricsSink {
    public init() {}

    public func recordLatency(command: String, milliseconds: Double) async {
        _ = command
        _ = milliseconds
    }

    public func incrementProviderFailure(command: String) async {
        _ = command
    }
}
