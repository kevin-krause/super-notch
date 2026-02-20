import Foundation

public actor PluginHostMetricsCollector {
    public private(set) var crashCountByPlugin: [String: Int] = [:]
    public private(set) var outgoingMessagesByPlugin: [String: Int] = [:]

    public init() {}

    public func recordCrash(pluginID: String) {
        crashCountByPlugin[pluginID, default: 0] += 1
    }

    public func recordOutgoingMessage(pluginID: String) {
        outgoingMessagesByPlugin[pluginID, default: 0] += 1
    }
}
