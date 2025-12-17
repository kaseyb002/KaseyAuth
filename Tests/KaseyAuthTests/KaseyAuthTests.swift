@preconcurrency import Combine
import Foundation
import KaseyAuthClient
import KaseyAuthDataStore
import KaseyAuthModel
import KaseyAuthScreens
import KaseyAuthTokenProvider
import KaseyAuthUI
import KaseyCodableStore
import Testing
import UIKit

@MainActor
@Test func makeScreensNavigator() async throws {
    let savedTokenEventFileStore: JSONFileManagerCodableStore<SavedTokenEvent> = .init(
        fileName: "savedTokenEvent",
    )
    let authTokenProvider: DefaultAuthTokenProvider = .init(
        serviceKey: "com.kaseyAuth.tests",
        tokenKey: "123",
        savedTokenEventFileStore: savedTokenEventFileStore,
    )
    let httpClient: URLSession = .shared
    let authedHTTPClient: AuthedHTTPClient = .init(
        httpClient: httpClient,
        authTokenProvider: authTokenProvider,
    )
    let decoder: JSONDecoder = .init()
    decoder.dateDecodingStrategy = .iso8601
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let authClient: DefaultAuthClient = .init(
        hostAddress: .fake(),
        httpClient: authedHTTPClient,
        decoder: decoder,
    )
    struct DefaultAuthExternalDataStore: AuthExternalDataStore {
        func deleteStoredUser() async throws {}
        
        func deletePushRegistration() async throws {}
        
        func deleteCaches() async throws {}
        
        func registerForRemoteNotificationsIfAuthorizationHasBeenGranted() async throws {}
        
        var didDetectUnauthorized: AnyPublisher<Void, Never> {
            Empty().eraseToAnyPublisher()
        }
    }
    let authExternalDataStore: DefaultAuthExternalDataStore = .init()
    let authDataStore: DefaultAuthDataStore = .init(
        client: authClient,
        authTokenProvider: authTokenProvider,
        externalStore: authExternalDataStore,
    )
    let dataStore: KaseyAuthScreens.DefaultDataStore = .init(
        authDataStore: authDataStore
    )
    let deps: KaseyAuthScreens.Deps = .init(
        dataStore: dataStore,
        didSignIn: { result in
            print(result.isNewAccount)
        },
    )
    let navigator: KaseyAuthScreens.Navigator = .init(
        deps: deps,
        didSelectNavAction: { navAction, _ in
            print(navAction)
        },
    )
    let navigationController: UINavigationController = .init()
    let requiredData: SignInToContinueViewRequiredData = .init(
        context: .fake(),
    )
    navigator.presentSignInToContinue(
        requiredData: requiredData,
        on: navigationController,
    )
}
