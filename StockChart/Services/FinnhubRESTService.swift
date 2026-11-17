//
//  FinnhubService.swift
//  StockChart
//
//  Created by jake on 11/18/26.
//

import Foundation

enum FinnhubRESTServiceError: Error {
    case missingRequiredConfiguration
    case searchError
    case quoteError
}

struct FinnhubSearchRequest: APIClientRequest {
    let path: String
    let method: HTTPMethod
    let headers: [String:String]?
    let queryItems: [URLQueryItem]?
    
    init(query: String, apiKey: String) {
        path = "/search"
        method = .get
        headers = ["X-Finnhub-Token": apiKey]
        queryItems = [URLQueryItem(name: "q", value: query)]
    }
}

struct FinnhubQuoteRequest: APIClientRequest {
    let path: String
    let method: HTTPMethod
    let headers: [String:String]?
    let queryItems: [URLQueryItem]?
    
    init(symbol: String, apiKey: String) {
        path = "/quote"
        method = .get
        headers = ["X-Finnhub-Token": apiKey]
        queryItems = [URLQueryItem(name: "symbol", value: symbol)]
    }
}

protocol FinnhubRESTServiceProtocol {
    func searchSymbol(_ text: String) async -> Result<[FinnhubSearchResult], FinnhubRESTServiceError>
    func quoteSymbol(_ symbol: String) async -> Result<FinnhubQuoteResponse, FinnhubRESTServiceError>
}

final class FinnhubRESTService: FinnhubRESTServiceProtocol {
    private let keychain = KeychainService()
    private var searchCache = CacheService<FinnhubSearchResponse>()

    func searchSymbol(_ text: String) async -> Result<[FinnhubSearchResult], FinnhubRESTServiceError> {
        if let cached = await searchCache.get(text) {
            return .success(cached.result)
        }

        guard let baseURL = try? await keychain.get(key: "finnhub_baseURL"),
              let apiKey = try? await keychain.get(key: "finnhub_apiKey") else {
            return .failure(FinnhubRESTServiceError.missingRequiredConfiguration)
        }

        do {
            let client = APIClient(baseURL: URL(string: baseURL)!)
            let request = FinnhubSearchRequest(query: text, apiKey: apiKey)
            let decoded: FinnhubSearchResponse = try await client.request(request)
            await searchCache.put(key: text, value: decoded)
            return .success(decoded.result)
        } catch {
            return .failure(FinnhubRESTServiceError.searchError)
        }
    }
    
    func quoteSymbol(_ symbol: String) async -> Result<FinnhubQuoteResponse, FinnhubRESTServiceError> {
        guard let baseURL = try? await keychain.get(key: "finnhub_baseURL"),
              let apiKey = try? await keychain.get(key: "finnhub_apiKey") else {
            return .failure(FinnhubRESTServiceError.missingRequiredConfiguration)
        }

        do {
            let client = APIClient(baseURL: URL(string: baseURL)!)
            let request = FinnhubQuoteRequest(symbol: symbol, apiKey: apiKey)
            let decoded: FinnhubQuoteResponse = try await client.request(request)
            return .success(decoded)
        } catch {
            print(error.localizedDescription)
            return .failure(FinnhubRESTServiceError.quoteError)
        }
    }
}
