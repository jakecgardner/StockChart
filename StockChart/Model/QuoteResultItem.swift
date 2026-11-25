//
//  QuoteResultItem.swift
//  StockChart
//
//  Created by jake on 11/25/26.
//

import Foundation

struct QuoteResultItem {
    let currentPrice: Decimal
    let changeAmount: Decimal
    let changePercent: Decimal
    let highOfDay: Decimal
    let lowOfDay: Decimal
    let openingPrice: Decimal
    let priorClosingPrice: Decimal
    let timestamp: Double
}
