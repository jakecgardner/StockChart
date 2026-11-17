//
//  StockChartApp.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

@main
struct StockChartApp: App {
    func setupKeychain() async {
        do {
            let keychain = KeychainService()
            async let restURL = keychain.save(key: "finnhub_baseURL", value: "https://finnhub.io/api/v1")
            async let socketURL = keychain.save(key: "finnhub_websocketURL", value: "wss://ws.finnhub.io")
            async let apiKey = keychain.save(key: "finnhub_apiKey", value: "")
            let (_, _, _) = try await (restURL, socketURL, apiKey)
        } catch {
            print(error.localizedDescription)
        }
    }

    var body: some Scene {
        WindowGroup {
            WatchListView()
                .task {
                    await setupKeychain()
                }
        }
    }
}
