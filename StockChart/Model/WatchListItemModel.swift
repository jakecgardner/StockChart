//
//  WatchListItem.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData
import Foundation

@Model
nonisolated final class WatchListItemModel {
    @Attribute(.unique) var symbol: String
    var companyName: String
    var addedAt: Date

    init(symbol: String, companyName: String) {
        self.symbol = symbol
        self.companyName = companyName
        self.addedAt = Date()
    }
}
