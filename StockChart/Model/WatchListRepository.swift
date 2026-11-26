//
//  WatchListRepository.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData
import Foundation

enum RepositoryError: Error {
    case Fetch
}

protocol Watchable {
    var symbol: String { get }
    var companyName: String { get }
}

protocol WatchListRepositoryProtocol {
    func fetch() -> Result<[WatchListItemModel], RepositoryError>
    func addToWatchList(_ model: Watchable) -> Bool
    func removeFromWatchList(_ model: Watchable) -> Bool
}

final class WatchListRepository: WatchListRepositoryProtocol {
    func fetch() -> Result<[WatchListItemModel], RepositoryError> {
        do {
            let context = ModelContext(SwiftDataManager.shared.container)
            let fetchDescriptor = FetchDescriptor<WatchListItemModel>()
            let results = try context.fetch(fetchDescriptor)
            return .success(results)
        } catch {
            print("Failed to fetch watchlist")
            return .failure(RepositoryError.Fetch)
        }
    }
    
    func addToWatchList(_ model: Watchable) -> Bool {
        do {
            let context = ModelContext(SwiftDataManager.shared.container)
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
            return true
        } catch {
            print("Failed to save watchlist item")
            return false
        }
    }
    
    func removeFromWatchList(_ model: Watchable) -> Bool {
        let context = ModelContext(SwiftDataManager.shared.container)
        let symbolId = model.symbol
        let fetchDescriptor = FetchDescriptor<WatchListItemModel>(
            predicate: #Predicate { $0.symbol == symbolId }
        )
        if let results = try? context.fetch(fetchDescriptor), let toRemove = results.first {
            context.delete(toRemove)
            try? context.save()
            return true
        }
        return false
    }
}
