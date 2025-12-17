import Foundation
import KaseyAuthModel
import KaseyHTTP
import KaseyExtensions

/// Provides default Request configuration for hitting our Django poker service
public protocol AuthedRequest: TypedHTTPRequestable where ResponseType: Decodable {
    var hostAddress: HostAddress { get }
    var path: String { get }
    var queryItems: [URLQueryItem]? { get }
}

extension AuthedRequest {
    public var url: URL? {
        var urlComponents: URLComponents = .init()
        urlComponents.scheme = hostAddress.scheme
        urlComponents.host = hostAddress.host
        urlComponents.port = hostAddress.port
        urlComponents.path = path
        urlComponents.queryItems = queryItems
        return urlComponents.url
    }
    
    public var queryItems: [URLQueryItem]? { nil }
    
    public func parse(_ response: HTTPResponse) throws -> ResponseType {
        guard let data = response.body,
              data.isEmpty == false
        else {
            throw HTTPError(
                code: .cannotDecodeResponse,
                request: response.request
            )
        }
        let decoder: JSONDecoder = .init()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(ResponseType.self, from: data)
        } catch {
            logIt(.error, "Failed to decode HTTPResponse", error: error)
            throw error
        }
    }
    
    public var encoder: JSONEncoder {
        let encoder: JSONEncoder = .init()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }
}

extension AuthedRequest where ResponseType == EmptyResponse {
    public func parse(_ response: HTTPResponse) throws -> ResponseType {
        EmptyResponse()
    }
}
