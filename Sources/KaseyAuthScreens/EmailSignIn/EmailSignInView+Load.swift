import Foundation

extension EmailSignInView {
    nonisolated static func load(
        dataStore: EmailSignInViewDataStore,
        requiredData: EmailSignInViewRequiredData,
        isPresentedModally: Bool
    ) async throws -> Model {
        return Model(
            completion: requiredData.completion
        )
    }
}
