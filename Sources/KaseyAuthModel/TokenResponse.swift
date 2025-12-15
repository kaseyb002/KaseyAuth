import Foundation

public struct TokenResponse: Decodable, Sendable {
    public let token: String
    public let isNew: Bool?
    
    public init(
        token: String,
        isNew: Bool?
    ) {
        self.token = token
        self.isNew = isNew
    }
}
