import Foundation

public enum NavAction {
    case debugMenu
    case emailSignIn(completion: @MainActor @Sendable () -> Void)
    case googleSignIn(handleToken: @MainActor @Sendable (Result<String, Error>) -> Void)
    case dismiss(completion: @MainActor () -> Void = {})
    case getHelp
}
