import Foundation
import KaseyAuthModel

extension SignInToContinueView {
    struct Deps {
        let dataStore: SignInToContinueViewDataStore
        let appleSignInController: AppleSignInController
        let didSelectNavAction: (NavAction) -> Void
        let didSignIn: @MainActor (SignedInResult) -> Void
    }
}
