//
//  Mocks.swift
//  StockChart
//
//  Created by jake on 11/26/26.
//

@testable import StockChart

final class MockWatchListRepository: WatchListRepositoryProtocol {
    private var fetchHandler: () -> Result<[StockChart.WatchListItemModel], StockChart.RepositoryError>
    private var addToWatchListHandler: (_ model: any StockChart.Watchable) -> Bool
    private var removeFromWatchListHandler: (_ model: any StockChart.Watchable) -> Bool

    init(
        fetchHandler: @escaping () -> Result<[StockChart.WatchListItemModel], StockChart.RepositoryError>,
        addToWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Bool,
        removeFromWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Bool
    ) {
        self.fetchHandler = fetchHandler
        self.addToWatchListHandler = addToWatchListHandler
        self.removeFromWatchListHandler = removeFromWatchListHandler
    }
    
    func fetch() -> Result<[StockChart.WatchListItemModel], StockChart.RepositoryError> {
        return self.fetchHandler()
    }
    
    func addToWatchList(_ model: any StockChart.Watchable) -> Bool {
        return self.addToWatchListHandler(model)
    }
    
    func removeFromWatchList(_ model: any StockChart.Watchable) -> Bool {
        return self.removeFromWatchListHandler(model)
    }
}

final class MockWatchListRepositoryFactory {
    static func build(
        fetchHandler: @escaping () -> Result<[StockChart.WatchListItemModel], StockChart.RepositoryError>,
        addToWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Bool,
        removeFromWatchListHandler: @escaping (_ model: any StockChart.Watchable) -> Bool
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
