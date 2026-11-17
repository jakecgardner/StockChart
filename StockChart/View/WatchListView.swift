//
//  ContentView.swift
//  StockChart
//
//  Created by jake on 11/16/26.
//

import SwiftUI

struct WatchListItemView: View {
    let item: WatchListItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.symbol)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                Text(item.companyName)
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(item.lastPrice, format: .currency(code: "US"))
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                HStack {
                    Text(item.changeAmount, format: .currency(code: "US"))
                        .foregroundStyle(.secondary)
                    Text(item.changePercent, format: .percent)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct WatchListView: View {
    @State private var viewModel = WatchListViewModel()

    var body: some View {
        NavigationStack {
            if viewModel.hasError {
                Text("Something went wrong.")
            } else {
                List {
                    ForEach(viewModel.watchlist, id: \.symbol) { item in
                        WatchListItemView(item: item)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.plain)
            }
        }
        .onAppear {
            viewModel.fetchWatchlist()
        }
    }
}

