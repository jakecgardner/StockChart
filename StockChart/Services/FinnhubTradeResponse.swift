//
//  FinnhubTradeResponse.swift
//  StockChart
//
//  Created by jake on 11/19/26.
//

import Foundation

struct FinnhubTradeData: Decodable {
    let p: Decimal
    let s: String
    let t: Double
    let v: Decimal
}

struct FinnhubTradeResponse: Decodable {
    let type: String
    let data: [FinnhubTradeData]?
}
