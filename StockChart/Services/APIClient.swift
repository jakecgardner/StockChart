//
//  APIClient.swift
//  StockChart
//
//  Created by jake on 11/18/26.
//

import Foundation

enum APIClientError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case networkError
    case httpError(statusCode: Int)
    case invalidRequest
    case unauthorized
    case forbidden
    case notFound
    case serverError
    
    var errorDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to decode \(error.localizedDescription)"
        case .invalidRequest:
            return "Invalid request"
        case .networkError:
            return "Network error"
        case .httpError(let statusCode):
            return "Http error \(statusCode)"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Forbidden"
        case .notFound:
            return "Resource not found"
        case .serverError:
            return "Server error"
        }
    }
}

enum HTTPMethod: String {
    case get = "GET"
}

protocol APIClientRequest {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var queryItems: [URLQueryItem]? { get }
}

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: APIClientRequest) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
     
    init(
        baseURL: URL,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder(),
        encoder: JSONEncoder = JSONEncoder()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
        self.encoder = encoder
    }
    
    func request<T: Decodable>(_ endpoint: APIClientRequest) async throws -> T {
        let request = try buildRequest(for: endpoint)
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIClientError.decodingError(error)
        }
    }
    
    private func buildRequest(for endpoint: APIClientRequest) throws -> URLRequest {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: true)
        components?.path += endpoint.path
        components?.queryItems = endpoint.queryItems
 
        guard let url = components?.url else {
            throw APIClientError.invalidURL
        }
 
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
 
        endpoint.headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        return request
    }
    
    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIClientError.invalidResponse
        }
 
        switch(httpResponse.statusCode) {
        case 200...299:
            return
        case 400:
            throw APIClientError.invalidRequest
        case 401:
            throw APIClientError.unauthorized
        case 403:
            throw APIClientError.forbidden
        case 404:
            throw APIClientError.notFound
        case 500...599:
            throw APIClientError.serverError
        default:
            throw APIClientError.httpError(statusCode: httpResponse.statusCode)
        }
    }
}
