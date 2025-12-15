import Foundation

extension TokenResponse {
    public static func fake(
        token: String = UUID().uuidString,
        isNew: Bool? = false
    ) -> TokenResponse {
        .init(
            token: token,
            isNew: isNew
        )
    }
}
