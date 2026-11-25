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
                if item.lastPrice == 0 {
                    Text("-")
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                } else {
                    Text(item.lastPrice, format: .currency(code: "US"))
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                }
            }
        }
    }
}

struct WatchListView: View {
    @State private var viewModel = WatchListViewModel()
    @State private var showSearchView: Bool = false

    private func deleteItems(at offsets: IndexSet) {
        viewModel.removeWatchListItems(atOffsets: offsets)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.hasError {
                    Text("Something went wrong.")
                } else {
                    List {
                        ForEach(viewModel.watchlist, id: \.symbol) { item in
                            NavigationLink(value: item, label: {
                                WatchListItemView(item: item)
                                    .task {
                                        await viewModel.getCurrentPrice(item)
                                    }
                            })
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .navigationDestination(for: WatchListItem.self) { item in
                        ChartView(viewModel: ChartViewModel(symbol: item.symbol))
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        showSearchView.toggle()
                    }, label: {
                        Label("Search symbol", systemImage: "magnifyingglass")
                    })
                    .sheet(isPresented: $showSearchView) {
                        SearchView(onDismiss: {
                            viewModel.fetchWatchlist()
                        })
                    }
                }
            }
        }
        .task {
            viewModel.fetchWatchlist()
        }
    }
}

