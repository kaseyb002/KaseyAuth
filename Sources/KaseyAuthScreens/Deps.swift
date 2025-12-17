import Foundation
import KaseyAuthModel

public struct Deps {
    let dataStore: DataStore
    let didSignIn: @MainActor (SignedInResult) -> Void
    
    public init(
        dataStore: DataStore,
        didSignIn: @MainActor @escaping (SignedInResult) -> Void,
    ) {
        self.dataStore = dataStore
        self.didSignIn = didSignIn
    }
}
