//
//  SearchView.swift
//  StockChart
//
//  Created by jake on 11/17/26.
//

import SwiftUI

struct SearchResultItemView: View {
    var item: SearchResultItem
    var viewModel: SearchViewModel
    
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
                if item.added {
                    Button(action: {
                        Task { await viewModel.removeFromWatchList(item) }
                    }, label: {
                        Image(systemName: "checkmark")
                    })
                } else {
                    Button(action: {
                        Task { await viewModel.addToWatchList(item) }
                    }, label: {
                        Image(systemName: "plus")
                    })
                }
            }
        }
    }
}

struct SearchView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var viewModel = SearchViewModel()
    
    var onDismiss: (() -> Void)?
    
    @State private var searchQuery = ""

    private var searchBox: some View {
        TextField("Enter a symbol", text: $searchQuery)
            .autocorrectionDisabled()
            .padding(10)
            .background(.tertiary.opacity(0.3), in: .rect(cornerRadius: 12))
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .task(id: searchQuery) {
                guard !searchQuery.isEmpty else { return }
                
                Task {
                    try? await Task.sleep(for: .seconds(1))
                    if !Task.isCancelled {
                        await viewModel.searchSymbol(searchQuery)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: {
                        onDismiss?()
                        dismiss()
                    }, label: {
                        Label("Cancel", systemImage: "xmark")
                    })
                }
            }
    }

    var body: some View {
        NavigationStack {
            VStack {
                searchBox

                if viewModel.state == .searching {
                    Text("Searching...")
                } else if viewModel.state == .error {
                    ContentUnavailableView.search(text: "Something went wrong")
                } else if viewModel.state == .noResults {
                    ContentUnavailableView.search(text: "No results matching that query")
                } else if viewModel.searchResults.count > 0 {
                    List {
                        ForEach(viewModel.searchResults, id: \.hashValue) { result in
                            SearchResultItemView(item: result, viewModel: viewModel)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Add Symbol")
            .navigationBarTitleDisplayMode(.inline)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
