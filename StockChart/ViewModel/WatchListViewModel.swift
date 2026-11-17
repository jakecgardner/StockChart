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
            watchlist = items
        case .failure:
            hasError = true
        }
    }
}
