import Foundation
import KaseyAuthModel

public protocol AuthClient: Actor, Sendable {
    func createAccount(
        email: String,
        password: String
    ) async throws -> TokenResponse

    func signIn(
        method: SignInMethod
    ) async throws -> TokenResponse
    
    func update(hostAddress: HostAddress) async throws
    
    var hostAddress: HostAddress { get }
}
