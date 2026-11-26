//
//  WatchlistViewModel.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

@Observable
final class WatchListViewModel {
    @ObservationIgnored
    private let repository: WatchListRepositoryProtocol

    @ObservationIgnored
    private let finnhubService: FinnhubRESTServiceProtocol
    
    init(
        repository: WatchListRepositoryProtocol = WatchListRepository(),
        finnhubService: FinnhubRESTServiceProtocol = FinnhubRESTService()
    ) {
        self.repository = repository
        self.finnhubService = finnhubService
    }
    
    var watchlist = [WatchListItem]()
    var hasError: Bool = false
    
    func fetchWatchlist() {
        let result = repository.fetch()
        switch (result) {
        case .success(let savedItems):
            hasError = false
            let saved = savedItems.map { ($0.symbol, WatchListItem(symbol: $0.symbol, companyName: $0.companyName)) }
            let withPrice = watchlist.map { ($0.symbol, $0) }
            let merged = Array(
                Dictionary(
                    saved + withPrice,
                    uniquingKeysWith: { (_, last) in last }
                ).values
            )
            watchlist = merged
        case .failure:
            hasError = true
        }
    }
    
    func removeWatchListItems(atOffsets: IndexSet) {
        for index in atOffsets {
            _ = repository.removeFromWatchList(watchlist[index])
        }
    }
    
    func getCurrentPrice(_ item: WatchListItem) async {
        let result = await finnhubService.quoteSymbol(item.symbol)
        switch(result) {
        case .success(let data):
            watchlist = watchlist.map {
                if $0.symbol == item.symbol {
                    return WatchListItem(symbol: item.symbol, companyName: item.companyName, lastPrice: data.c)
                } else {
                    return $0
                }
            }
        case .failure:
            return
        }
    }
}
