//
//  SearchViewModel.swift
//  StockChart
//
//  Created by jake on 11/17/26.
//

import SwiftUI

@Observable
final class SearchViewModel {
    enum SearchState {
        case idle
        case searching
        case noResults
        case error
    }
    var state: SearchState = .idle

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

    var searchResults = [SearchResultItem]()

    func searchSymbol(_ query: String) async {
        state = .searching
        
        let result = await finnhubService.searchSymbol(query)
        switch(result) {
        case .success(let items):
            var uniques = [String:SearchResultItem]()
            for item in items {
                uniques[item.symbol] = SearchResultItem(symbol: item.symbol, companyName: item.description, added: false)
            }
            searchResults = Array(uniques.values).sorted(by: { $0.symbol < $1.symbol })
            state = items.count == 0 ? .noResults : .idle
        case .failure:
            searchResults = []
            state = .error
        }
    }

    private func setAddedFor(_ model: SearchResultItem, added: Bool) {
        searchResults = searchResults.map { result in
            if result != model {
                return result
            }
            return SearchResultItem(symbol: result.symbol, companyName: result.companyName, added: added)
        }
    }

    func addToWatchList(_ model: SearchResultItem) async {
        do {
            try repository.addToWatchList(model)
            setAddedFor(model, added: true)
        } catch {
            // todo: show toast
        }
    }

    func removeFromWatchList(_ model: SearchResultItem) async {
        do {
            try repository.removeFromWatchList([model.symbol])
            setAddedFor(model, added: false)
        } catch {
            // todo: show toast
        }
    }
}
