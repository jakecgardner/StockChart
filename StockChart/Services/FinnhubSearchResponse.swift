//
//  FinnhubSearchResponse.swift
//  StockChart
//
//  Created by jake on 11/18/26.
//

struct FinnhubSearchResponse: Decodable {
    let count: Int
    let result: [FinnhubSearchResult]
}

struct FinnhubSearchResult: Decodable {
    let description: String
    let displaySymbol: String
    let symbol: String
    let type: String
}
