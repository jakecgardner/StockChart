//
//  WatchListRepository.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData
import Foundation

nonisolated protocol Watchable: Sendable {
    var symbol: String { get }
    var companyName: String { get }
}

protocol WatchListRepositoryProtocol {
    func fetch() throws -> [WatchListItemModel]
    func addToWatchList(_ model: Watchable) throws
    func removeFromWatchList(_ symbols: [String]) throws
}

final class WatchListRepository: WatchListRepositoryProtocol {
    private let container: ModelContainer

    init(
        container: ModelContainer = SwiftDataManager.shared.container
    ) {
        self.container = container
    }

    func fetch() throws -> [WatchListItemModel] {
        let context = ModelContext(self.container)
        var fetchDescriptor = FetchDescriptor<WatchListItemModel>()
        fetchDescriptor.sortBy = [SortDescriptor(\.addedAt)]
        let results = try context.fetch(fetchDescriptor)
        return results
    }

    func addToWatchList(_ model: Watchable) throws {
        let context = ModelContext(self.container)
        let symbolId = model.symbol
        let fetchDescriptor = FetchDescriptor<WatchListItemModel>(
            predicate: #Predicate { $0.symbol == symbolId }
        )
        let results = try context.fetch(fetchDescriptor)
        if results.isEmpty {
            let newItem = WatchListItemModel(symbol: model.symbol, companyName: model.companyName)
            context.insert(newItem)
            try context.save()
        }
    }

    func removeFromWatchList(_ symbols: [String]) throws {
        let context = ModelContext(SwiftDataManager.shared.container)
        let fetchDescriptor = FetchDescriptor<WatchListItemModel>(
            predicate: #Predicate { symbols.contains($0.symbol) }
        )
        let results = try context.fetch(fetchDescriptor)
        for result in results {
            context.delete(result)
        }
        try context.save()
    }
}
