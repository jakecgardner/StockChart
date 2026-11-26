//
//  SearchViewModel.swift
//  StockChart
//
//  Created by jake on 11/17/26.
//

import SwiftUI

@Observable
final class SearchViewModel {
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

    var isSearching: Bool = false
    var noResults: Bool = false

    var errorSearching: Bool = false
    var errorAdding: Bool = false

    func searchSymbol(_ query: String) async {
        isSearching = true
        errorSearching = false
        noResults = false
        
        let result = await finnhubService.searchSymbol(query)
        switch(result) {
        case .success(let items):
            searchResults = items.map { SearchResultItem(symbol: $0.symbol, companyName: $0.description, added: false) }
            if items.count == 0 {
                noResults = true
            }
        case .failure:
            searchResults = []
            errorSearching = true
        }
        
        isSearching = false
    }
    
    func addToWatchList(_ model: SearchResultItem) {
        errorAdding = false
        
        if repository.addToWatchList(model) {
            searchResults = searchResults.map { result in
                if result != model {
                    return result
                }
                return SearchResultItem(symbol: result.symbol, companyName: result.companyName, added: true)
            }
        } else {
            errorAdding = true
        }
    }
    
    func removeFromWatchList(_ model: SearchResultItem) {
        if repository.removeFromWatchList(model) {
            searchResults = searchResults.map { result in
                if result != model {
                    return result
                }
                return SearchResultItem(symbol: result.symbol, companyName: result.companyName, added: false)
            }
        }
    }
}
