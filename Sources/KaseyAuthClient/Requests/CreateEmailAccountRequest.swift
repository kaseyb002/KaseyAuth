import KaseyAuthModel
import Foundation
import KaseyHTTP

struct CreateEmailAccountRequest: AuthedRequest {
    typealias ResponseType = TokenResponse
    
    let hostAddress: HostAddress
    let path: String = "/account/register"
    let emailAddress: String
    let password: String
    let method: HTTPMethod = .post
    
    var body: (any HTTPBody)? {
        JSONBody([
            "email": emailAddress,
            "password": password,
        ])
    }
}
