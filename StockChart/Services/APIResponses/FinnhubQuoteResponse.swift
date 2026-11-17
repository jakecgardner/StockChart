//
//  FinnhubQuoteResponse.swift
//  StockChart
//
//  Created by jake on 11/25/26.
//

import Foundation

struct FinnhubQuoteResponse: Decodable {
    let c: Decimal
    let d: Decimal
    let dp: Decimal
    let h: Decimal
    let l: Decimal
    let o: Decimal
    let pc: Decimal
    let t: Double
}
