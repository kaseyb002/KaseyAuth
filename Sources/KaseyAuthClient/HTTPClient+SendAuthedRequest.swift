import Foundation
import KaseyHTTP

extension HTTPClient {
    public func sendAuthedRequest<R: TypedHTTPRequestable> (
        _ request: R
    ) async throws -> R.ResponseType {
        do {
            return try await sendTyped(request)
        } catch let error as HTTPResponseError {
            let decoder: JSONDecoder = .init()
            decoder.dateDecodingStrategy = .iso8601
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            if let data: Data = error.response.body {
                // First try new DRF ValidationError format: ["error message"]
                if let validationError = try? decoder.decode(DRFValidationError.self, from: data) {
                    throw validationError
                }
                
                // Try old format: {"detail": "error message"}
                if let pokerFaceError = try? decoder.decode(DRFHTTPError.self, from: data) {
                    throw pokerFaceError
                }
            }
            
            // If neither format matched, throw original error
            throw error
        } catch {
            throw error
        }
    }
}
