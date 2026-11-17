//
//  Mocks.swift
//  StockChart
//
//  Created by jake on 11/26/26.
//

@testable import StockChart

final class MockWatchListRepository: WatchListRepositoryProtocol {
    private var fetchHandler: () -> [StockChart.WatchListItemModel]
    private var addToWatchListHandler: (_ model: any StockChart.Watchable) -> Void
    private var removeFromWatchListHandler: (_ symbols: [String]) -> Void

    init(
        fetchHandler: @escaping () -> [StockChart.WatchListItemModel],
        addToWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Void,
        removeFromWatchListHandler: @escaping (_ symbols: [String]) -> Void
    ) {
        self.fetchHandler = fetchHandler
        self.addToWatchListHandler = addToWatchListHandler
        self.removeFromWatchListHandler = removeFromWatchListHandler
    }
    
    func fetch() -> [StockChart.WatchListItemModel] {
        return self.fetchHandler()
    }
    
    func addToWatchList(_ model: any StockChart.Watchable) {
        return self.addToWatchListHandler(model)
    }
    
    func removeFromWatchList(_ symbols: [String]) {
        return self.removeFromWatchListHandler(symbols)
    }
}

final class MockWatchListRepositoryFactory {
    static func build(
        fetchHandler: @escaping () -> [StockChart.WatchListItemModel],
        addToWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Void,
        removeFromWatchListHandler: @escaping (_ symbols: [String]) -> Void
    ) -> WatchListRepositoryProtocol {
        let mockService = MockWatchListRepository(
            fetchHandler: fetchHandler,
            addToWatchListHandler: addToWatchListHandler,
            removeFromWatchListHandler: removeFromWatchListHandler
        )
        return mockService
    }
}

final class MockFinnhubRESTService: FinnhubRESTServiceProtocol {
    private var searchSymbolHandler: (_ text: String) async -> Result<[StockChart.FinnhubSearchResult], StockChart.FinnhubRESTServiceError>
    private var quoteSymbolHandler: (_ text: String) async -> Result<FinnhubQuoteResponse, StockChart.FinnhubRESTServiceError>

    init(
        searchSymbolHandler: @escaping (_ text: String) async ->
            Result<[StockChart.FinnhubSearchResult], StockChart.FinnhubRESTServiceError>,
        quoteSymbolHandler: @escaping (_ text: String) async ->
            Result<FinnhubQuoteResponse, StockChart.FinnhubRESTServiceError>
    ) {
        self.searchSymbolHandler = searchSymbolHandler
        self.quoteSymbolHandler = quoteSymbolHandler
    }

    func searchSymbol(_ text: String) async -> Result<[StockChart.FinnhubSearchResult], StockChart.FinnhubRESTServiceError> {
        return await self.searchSymbolHandler(text)
    }
    
    func quoteSymbol(_ symbol: String) async -> Result<StockChart.FinnhubQuoteResponse, StockChart.FinnhubRESTServiceError> {
        return await self.quoteSymbolHandler(symbol)
    }
}

final class MockFinnhubRESTServiceFactory {
    static func build(
        searchSymbolHandler: @escaping (_ text: String) async -> Result<[StockChart.FinnhubSearchResult], StockChart.FinnhubRESTServiceError>,
        quoteSymbolHandler: @escaping (_ text: String) async ->
            Result<FinnhubQuoteResponse, StockChart.FinnhubRESTServiceError>
    ) -> FinnhubRESTServiceProtocol {
        let mockService = MockFinnhubRESTService(searchSymbolHandler: searchSymbolHandler, quoteSymbolHandler: quoteSymbolHandler)
        return mockService
    }
}
