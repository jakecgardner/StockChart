//
//  WatchListItem.swift
//  StockChart
//
//  Created by jake on 11/20/26.
//

import Foundation

struct WatchListItem: Equatable, Identifiable, Hashable, Watchable {
    var id: String {
        return "\(symbol):\(lastPrice)"
    }

    var symbol: String
    var companyName: String
    
    var lastPrice: Decimal

    init(symbol: String, companyName: String, lastPrice: Decimal = 0.0) {
        self.symbol = symbol
        self.companyName = companyName
        self.lastPrice = lastPrice
    }
    
    static func ==(lhs: WatchListItem, rhs: WatchListItem) -> Bool {
        return lhs.hashValue == rhs.hashValue
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(symbol)
        hasher.combine(lastPrice)
    }
}
