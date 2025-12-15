import KaseyAuthModel
import Foundation
import KaseyHTTP

struct ObtainTokenRequest: AuthedRequest {
    typealias ResponseType = TokenResponse
    
    let hostAddress: HostAddress
    let path: String = "/account/api-token-auth"
    let username: String
    let password: String
    let method: HTTPMethod = .post
    
    var body: (any HTTPBody)? {
        JSONBody([
            "username": username,
            "password": password,
        ])
    }
}
