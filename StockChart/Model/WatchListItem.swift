//
//  WatchListItem.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData
import Foundation

@Model
final class WatchListItem {
    var symbol: String
    var companyName: String
    
    var lastPrice: Decimal
    var changeAmount: Decimal
    var changePercent: Decimal
    
    init(symbol: String, companyName: String) {
        self.symbol = symbol
        self.companyName = companyName
        self.lastPrice = 0.0
        self.changeAmount = 0.0
        self.changePercent = 0.0
    }
}
