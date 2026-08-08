import Foundation

public struct RemotePingMessage: Codable, Hashable, Sendable {
    public let probe: Int64

    public init(probe: Int64) {
        self.probe = probe
    }

    enum CodingKeys: String, CodingKey {
        case probe = "pt"
    }
}

public struct RemotePongMessage: Codable, Hashable, Sendable {
    public let probe: Int64

    public init(probe: Int64) {
        self.probe = probe
    }

    enum CodingKeys: String, CodingKey {
        case probe = "pt"
    }
}
