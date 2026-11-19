//
//  WatchlistViewModel.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

@Observable
@MainActor
final class WatchListViewModel {
    @ObservationIgnored
    private let repository = WatchListRepository()
    
    var watchlist = [WatchListItem]()
    var hasError: Bool = false
    
    func fetchWatchlist() {
        let result = repository.fetch()
        switch (result) {
        case .success(let items):
            hasError = false
            watchlist = items.map { WatchListItem(symbol: $0.symbol, companyName: $0.companyName) }
        case .failure:
            hasError = true
        }
    }
    
    func removeWatchListItems(atOffsets: IndexSet) {
        for index in atOffsets {
            _ = repository.removeFromWatchList(watchlist[index])
        }
    }
}
