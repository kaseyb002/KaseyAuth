import Foundation

public struct HostAddress: Equatable, Sendable {
    public let scheme: String
    public let host: String
    public let port: Int?
    
    public init(
        scheme: String,
        host: String,
        port: Int? = nil
    ) {
        self.scheme = scheme
        self.host = host
        self.port = port
    }
}
