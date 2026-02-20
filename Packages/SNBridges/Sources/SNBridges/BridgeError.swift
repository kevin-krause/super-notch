import Foundation

public enum BridgeError: Error, Equatable, Sendable {
    case unavailable(String)
}
