//
//  WatchListRepository.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData

enum RepositoryError: Error {
    case Fetch
}

final class WatchListRepository {
    init() {
        insertDummy()
    }

    func insertDummy() {
        let context = ModelContext(SwiftDataManager.shared.container)
        try? context.delete(model: WatchListItem.self)
        
        let models = [
            WatchListItem(symbol: "AAPL", companyName: "Apple Inc."),
            WatchListItem(symbol: "META", companyName: "Meta Platforms, Inc."),
            WatchListItem(symbol: "AMD", companyName: "Advanced Micro Devices Inc"),
            WatchListItem(symbol: "SNDK", companyName: "Sandisk Corporation"),
            WatchListItem(symbol: "TSM", companyName: "Taiwan Semiconductor Manufacturing Co., Ltd.")
        ]
        
        for model in models {
            context.insert(model)
        }
        
        try? context.save()
    }

    func fetch() -> Result<[WatchListItem], RepositoryError> {
        do {
            let context = ModelContext(SwiftDataManager.shared.container)
            let fetchDescriptor = FetchDescriptor<WatchListItem>()
            let results = try context.fetch(fetchDescriptor)
            return .success(results)
        } catch {
            print("Failed to fetch watchlist")
            return .failure(RepositoryError.Fetch)
        }
    }
}
