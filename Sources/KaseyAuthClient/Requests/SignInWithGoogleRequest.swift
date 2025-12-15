import KaseyAuthModel
import Foundation
import KaseyHTTP

struct SignInWithGoogleRequest: AuthedRequest {
    typealias ResponseType = KeyResponse
    
    let hostAddress: HostAddress
    let path: String = "/auth/google"
    let token: String
    let method: HTTPMethod = .post
    
    var body: (any HTTPBody)? {
        JSONBody([
            "access_token": token,
        ])
    }
}
