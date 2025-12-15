import Foundation
import KaseyAuthModel

public protocol AuthClient: Sendable {
    func createAccount(
        email: String,
        password: String
    ) async throws -> TokenResponse

    func signIn(
        method: SignInMethod
    ) async throws -> TokenResponse
}
