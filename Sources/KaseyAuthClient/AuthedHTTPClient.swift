import KaseyAuthTokenProvider
import Combine
import Foundation
import KaseyHTTP

public final actor AuthedHTTPClient: HTTPClient {
    private let httpClient: any HTTPClient & Sendable
    private let authTokenProvider: any AuthTokenProvider
    private let didDetectUnauthorizedSubject: PassthroughSubject<Void, Never> = .init()
    public var didDetectUnauthorized: AnyPublisher<Void, Never> {
        didDetectUnauthorizedSubject.eraseToAnyPublisher()
    }
    
    public init(
        httpClient: any HTTPClient & Sendable,
        authTokenProvider: any AuthTokenProvider
    ) {
        self.httpClient = httpClient
        self.authTokenProvider = authTokenProvider
    }
    
    public func send(
        _ request: any HTTPRequestable
    ) async throws -> HTTPResponse {
        guard let urlPath: String = request.url?.absoluteString else {
            throw AuthError.emptyURL
        }
        var timeTracker: TimeTracker = .init(
            operation: "\(request.method.rawValue) \(urlPath)"
        )
        do {
            let authenticatedRequest: AuthenticatedRequest = try await authenticatedRequest(
                request: request
            )
            let response: HTTPResponse = try await httpClient.send(authenticatedRequest)
            timeTracker.endTracking()
            logIt(.info, "🌐 \(timeTracker.timeElapsedLogValue) \(Date.now.formatted(date: .omitted, time: .complete))")
            return response
        } catch let error as HTTPResponseError {
            if let status: HTTPResponseStatus = error.response.status,
               status == .unauthorized {
                didDetectUnauthorizedSubject.send(())
            }
            logIt(.error, "🌐 \(urlPath) Failed", error: error)
            throw error
        } catch let error as HTTPError {
            logIt(.error, "🌐 \(urlPath) Failed", error: error)
            throw KaseyClientError.httpKitError(error)
        } catch let error as AuthError {
            if error == .notSignedIn {
                didDetectUnauthorizedSubject.send(())
            }
            logIt(.error, "🌐 \(urlPath) Failed", error: error)
            throw error
        } catch {
            logIt(.error, "🌐 \(urlPath) Failed", error: error)
            throw error
        }
    }
            
    private func authenticatedRequest(
        request: any HTTPRequestable
    ) async throws -> AuthenticatedRequest {
        guard let token: String = try await authTokenProvider.token() else {
            throw AuthError.notSignedIn
        }
        return AuthenticatedRequest(
            request: request,
            token: token
        )
    }
    
    private struct AuthenticatedRequest: HTTPRequestable {
        let request: HTTPRequestable
        let token: String
        
        var url: URL? { request.url }
        var method: HTTPMethod { request.method }
        var body: HTTPBody? { request.body }
        var cachePolicy: URLRequest.CachePolicy { request.cachePolicy }
        var timeoutInterval: TimeInterval { request.timeoutInterval }
        
        var headers: [String : String] {
            var authenticatedHeaders: [String: String] = request.headers
            authenticatedHeaders["Authorization"] = "Token \(token)"
            return authenticatedHeaders
        }
    }
}
