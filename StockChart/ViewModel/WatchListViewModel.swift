//
//  WatchlistViewModel.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

@Observable
final class WatchListViewModel {
    enum WatchListState {
        case idle
        case fetching
        case error
    }
    var state: WatchListState = .idle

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

    func fetchWatchlist() {
        guard state != .fetching else { return }

        do {
            state = .fetching
            let savedItems = try repository.fetch()
            var uniques = [String:WatchListItem]()
            for saved in savedItems {
                uniques[saved.symbol] = WatchListItem(symbol: saved.symbol, companyName: saved.companyName, addedAt: saved.addedAt)
            }
            for item in watchlist {
                if uniques.keys.contains(item.symbol) {
                    uniques[item.symbol]?.lastPrice = item.lastPrice
                }
            }
            watchlist = Array(uniques.values).sorted(by: { $0.addedAt < $1.addedAt })
            state = .idle
        } catch {
            state = .error
        }
    }

    func removeWatchListItems(atOffsets: IndexSet) {
        let symbols = atOffsets.map { watchlist[$0].symbol }
        try? repository.removeFromWatchList(symbols)
        for index in atOffsets {
            watchlist.remove(at: index)
        }
    }

    func getCurrentPrice(_ item: WatchListItem) async {
        let result = await finnhubService.quoteSymbol(item.symbol)
        switch(result) {
        case .success(let data):
            if let index = watchlist.firstIndex(where: { $0.symbol == item.symbol }) {
                watchlist[index].lastPrice = data.c
            }
        case .failure:
            return
        }
    }
}
