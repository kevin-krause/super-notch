import Foundation
import SNPluginHost

private let decoder = JSONDecoder()
private let encoder = JSONEncoder()

private func write(_ envelope: IPCEnvelope) {
    guard let data = try? encoder.encode(envelope) else {
        return
    }
    var framed = data
    framed.append(0x0A)
    FileHandle.standardOutput.write(framed)
}

while let line = readLine() {
    guard let data = line.data(using: .utf8),
          let incoming = try? decoder.decode(IPCEnvelope.self, from: data) else {
        continue
    }

    switch incoming.method {
    case "heartbeat":
        write(
            IPCEnvelope(
                messageID: incoming.messageID,
                pluginID: incoming.pluginID,
                method: "heartbeatAck"
            )
        )
    case "echo":
        write(
            IPCEnvelope(
                messageID: incoming.messageID,
                pluginID: incoming.pluginID,
                method: "echoResponse",
                payload: incoming.payload
            )
        )
    case "suspend":
        write(
            IPCEnvelope(
                messageID: incoming.messageID,
                pluginID: incoming.pluginID,
                method: "suspended"
            )
        )
    case "resume":
        write(
            IPCEnvelope(
                messageID: incoming.messageID,
                pluginID: incoming.pluginID,
                method: "running"
            )
        )
    case "crash":
        exit(1)
    default:
        write(
            IPCEnvelope(
                messageID: incoming.messageID,
                pluginID: incoming.pluginID,
                method: "ack"
            )
        )
    }
}
