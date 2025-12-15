import Combine
import Foundation
import KaseyAuthClient
import KaseyAuthModel
import KaseyAuthTokenProvider

public final actor AuthDataStore {
    public let didSignIn: PassthroughSubject<Void, Never> = .init()
    public let didSignOut: PassthroughSubject<Void, Never> = .init()
    private let client: AuthClient
    private let authTokenProvider: any AuthTokenProvider
    private let externalStore: AuthExternalDataStore
    private var subscriptions: Set<AnyCancellable> = []
    private var didSignInSubscription: AnyCancellable?
    private var didSignOutSubscription: AnyCancellable?

    public init(
        client: AuthClient,
        authTokenProvider: any AuthTokenProvider,
        externalStore: AuthExternalDataStore
    ) {
        self.client = client
        self.authTokenProvider = authTokenProvider
        self.externalStore = externalStore
        
        Task {
            await setupSubcriptions()
        }
    }
}

extension AuthDataStore {
    public func signIn(method: SignInMethod) async throws -> TokenResponse {
        let tokenResponse: TokenResponse = try await client.signIn(method: method)
        try await authTokenProvider.save(token: tokenResponse.token)
        try await externalStore.registerForRemoteNotificationsIfAuthorizationHasBeenGranted()
        didSignIn.send()
        return tokenResponse
    }
    
    public func createAccount(
        email: String,
        password: String
    ) async throws -> TokenResponse {
        let tokenResponse: TokenResponse = try await client.createAccount(
            email: email,
            password: password
        )
        try await authTokenProvider.save(token: tokenResponse.token)
        didSignIn.send()
        return tokenResponse
    }

    public func isAuthenticated() async throws -> Bool {
        let isAuthenticated: Bool = try await authTokenProvider.token() != nil
        if isAuthenticated == false { // handle some other way
            try await removeStoredUser()
        }
        return isAuthenticated
    }
    
    public func signOut() async throws {
        try await removeStoredUser()
        didSignOut.send()
    }
    
    public func removeStoredUser() async throws {
        try? await externalStore.deletePushRegistration()
        try? await externalStore.deleteStoredUser()
        try? await externalStore.deleteCaches()
        try await authTokenProvider.removeToken()
    }
}

// MARK: - Subscriptions
extension AuthDataStore {
    private func setupSubcriptions() {
        setupDidDetectUnauthorizedSubscription()

        didSignInSubscription = didSignIn
            .sink { [weak self] in
                Task { [weak self] in
                    await self?.setupDidDetectUnauthorizedSubscription()
                }
            }
    }
    
    private func setupDidDetectUnauthorizedSubscription() {
        didSignOutSubscription = externalStore.didDetectUnauthorized
            .sink { [weak self] in
                // avoid repeated calls
                Task { [weak self] in
                    await self?.handleUnauthorizedDetected()
                }
            }
    }
    
    private func handleUnauthorizedDetected() {
        didSignOutSubscription?.cancel()
        didSignOutSubscription = nil
        Task {
            try? await signOut()
        }
    }
}

public protocol AuthExternalDataStore: Sendable {
    func deleteStoredUser() async throws
    func deletePushRegistration() async throws
    func deleteCaches() async throws
    func registerForRemoteNotificationsIfAuthorizationHasBeenGranted() async throws

    var didDetectUnauthorized: PassthroughSubject<Void, Never> { get }
}
