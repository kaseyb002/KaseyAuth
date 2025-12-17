import Foundation
import KaseyAuthModel

public protocol DataStore:
    EmailSignInViewDataStore,
    SignInToContinueViewDataStore,
    Actor,
    Sendable
{
    func isDebugMenuEnabled() async throws -> Bool
    func hostAddress() async throws -> HostAddress
}
