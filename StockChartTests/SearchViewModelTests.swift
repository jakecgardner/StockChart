//
//  SearchViewModelTests.swift
//  SearchViewModelTests
//
//  Created by jake on 11/26/26.
//

import Testing
@testable import StockChart
internal import Foundation

@MainActor
struct SearchViewModelTests {

    @Test func searchSymbolSuccess() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in
                return .success([FinnhubSearchResult(description: "Test", displaySymbol: "TEST", symbol: "TEST", type: "CO")])
            },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = SearchViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        await viewModel.searchSymbol("TEST")

        #expect(viewModel.errorSearching == false)
        #expect(viewModel.noResults == false)
        #expect(viewModel.searchResults.count == 1)
        #expect(await viewModel.searchResults[0].symbol == "TEST")
    }
    
    @Test func searchSymbolSuccessNoResult() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in .success([]) },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = SearchViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        await viewModel.searchSymbol("TEST")

        #expect(viewModel.errorSearching == false)
        #expect(viewModel.noResults == true)
        #expect(viewModel.searchResults.count == 0)
    }
    
    @Test func searchSymbolFailure() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in
                return .failure(FinnhubRESTServiceError.searchError)
            },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = SearchViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        await viewModel.searchSymbol("TEST")

        #expect(viewModel.errorSearching == true)
        #expect(viewModel.searchResults.count == 0)
    }
    
    @Test func addToWatchlist() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in .success([]) },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = SearchViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        let existing = SearchResultItem(symbol: "TEST", companyName: "Test Inc", added: false)
        viewModel.searchResults = [existing]
        viewModel.addToWatchList(existing)
        
        #expect(viewModel.searchResults.count == 1)
        #expect(viewModel.searchResults[0].symbol == "TEST")
        #expect(viewModel.searchResults[0].added == true)
    }
    
    @Test func removeFromWatchlist() async throws {
        let mockRESTService = MockFinnhubRESTServiceFactory.build(
            searchSymbolHandler: { _ in .success([]) },
            quoteSymbolHandler: { _ in .success(FinnhubQuoteResponse(c: 0, d: 0, dp: 0, h: 0, l: 0, o: 0, pc: 0, t: 0))}
        )
        let mockRepository = MockWatchListRepositoryFactory.build(
            fetchHandler: { .success([]) },
            addToWatchListHandler: { _ in true },
            removeFromWatchListHandler: { _ in true })

        let viewModel = SearchViewModel(
            repository: mockRepository,
            finnhubService: mockRESTService
        )
        let existing = SearchResultItem(symbol: "TEST", companyName: "Test Inc", added: true)
        viewModel.searchResults = [existing]
        viewModel.removeFromWatchList(existing)
        
        #expect(viewModel.searchResults.count == 1)
        #expect(viewModel.searchResults[0].symbol == "TEST")
        #expect(viewModel.searchResults[0].added == false)
    }

}
