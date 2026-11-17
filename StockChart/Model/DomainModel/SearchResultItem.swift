//
//  SearchResultItem.swift
//  StockChart
//
//  Created by jake on 11/17/26.
//

struct SearchResultItem: Equatable, Identifiable, Hashable, Watchable {
    var id: String {
        symbol
    }
    
    var symbol: String
    var companyName: String
    var added: Bool = false
    
    static func ==(lhs: SearchResultItem, rhs: SearchResultItem) -> Bool {
        return lhs.hashValue == rhs.hashValue
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(symbol)
        hasher.combine(added)
    }
}
