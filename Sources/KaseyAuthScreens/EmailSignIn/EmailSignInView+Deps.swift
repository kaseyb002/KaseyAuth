import Foundation
import KaseyAuthModel

extension EmailSignInView {
    struct Deps {
        let dataStore: EmailSignInViewDataStore
        let didSelectNavAction: (NavAction) -> Void
    }
}
