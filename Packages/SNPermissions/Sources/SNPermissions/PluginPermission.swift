import Foundation

public enum PluginPermission: Hashable, Sendable, Codable {
    case clipboardRead
    case clipboardReadWrite
    case calendarRead
    case notificationsWrite
    case storageLocal
    case network(host: String)

    public init?(rawPermission: String) {
        switch rawPermission {
        case "clipboard:read":
            self = .clipboardRead
        case "clipboard:read-write":
            self = .clipboardReadWrite
        case "calendar:read":
            self = .calendarRead
        case "notifications:write":
            self = .notificationsWrite
        case "storage:local":
            self = .storageLocal
        default:
            if rawPermission.hasPrefix("network:"), rawPermission.count > "network:".count {
                self = .network(host: String(rawPermission.dropFirst("network:".count)))
            } else {
                return nil
            }
        }
    }

    public var rawPermission: String {
        switch self {
        case .clipboardRead:
            return "clipboard:read"
        case .clipboardReadWrite:
            return "clipboard:read-write"
        case .calendarRead:
            return "calendar:read"
        case .notificationsWrite:
            return "notifications:write"
        case .storageLocal:
            return "storage:local"
        case let .network(host):
            return "network:\(host)"
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        guard let permission = PluginPermission(rawPermission: raw) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid permission: \(raw)")
        }
        self = permission
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawPermission)
    }
}
