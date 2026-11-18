//
//  StockChartApp.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

@main
struct StockChartApp: App {
    init() {
        do {
            try KeychainService.save(key: "finnhub_baseURL", value: "https://finnhub.io/api/v1")
            try KeychainService.save(key: "finnhub_websocketURL", value: "wss://ws.finnhub.io")
            try KeychainService.save(key: "finnhub_apiKey", value: "")
        } catch {
            print(error.localizedDescription)
        }
    }

    var body: some Scene {
        WindowGroup {
            WatchListView()
        }
    }
}
