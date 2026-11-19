//
//  WatchListItem.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData
import Foundation

@Model
final class WatchListItemModel {
    var symbol: String
    var companyName: String

    init(symbol: String, companyName: String) {
        self.symbol = symbol
        self.companyName = companyName
    }
}
