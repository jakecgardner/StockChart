//
//  WatchListViewModelTests.swift
//  StockChart
//
//  Created by jake on 11/26/26.
//

import Testing
@testable import StockChart
internal import Foundation

@MainActor
struct WatchListViewModelTests {
    @Test func fetchWatchlistMergesNewItems() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in .success([]) },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: {
                .success([
                    WatchListItemModel(symbol: "TEST", companyName: "Test Inc"),
                    WatchListItemModel(symbol: "TEST2", companyName: "New Test Inc")
                ])
            },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = WatchListViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        let existing = WatchListItem(symbol: "TEST", companyName: "Test Inc", lastPrice: 100.1)
        viewModel.watchlist = [existing]
        viewModel.fetchWatchlist()
        
        #expect(viewModel.watchlist.count == 2)
        for item in viewModel.watchlist where item.symbol == "TEST" {
            #expect(item.lastPrice == 100.1)
        }
    }
    
    @Test func getCurrentPriceUpdatesPrice() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in .success([]) },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 102.12, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = WatchListViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        let existing = WatchListItem(symbol: "TEST", companyName: "Test Inc")
        viewModel.watchlist = [existing]
        await viewModel.getCurrentPrice(existing)
        
        #expect(viewModel.watchlist.count == 1)
        #expect(viewModel.watchlist[0].lastPrice == 102.12)
    }
}
