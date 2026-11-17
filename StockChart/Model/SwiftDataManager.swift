//
//  SwiftDataManager.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftData

actor SwiftDataManager {
    static let shared = SwiftDataManager()
    let container: ModelContainer
    
    private init() {
        let schema = Schema([
            WatchListItemModel.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
