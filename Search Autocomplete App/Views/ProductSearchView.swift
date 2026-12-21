//
//  ProductSearchView.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import SwiftUI

struct ProductSearchView: View {
    
    // Keep the same model when SwiftUI redraws the screen.
    @StateObject private var viewModel = ProductViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 2) {
                
                searchBar
                
                searchContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Search Items")
            .navigationBarTitleDisplayMode(.inline)
            // Restart the search whenever the text changes.
            .task(id: viewModel.searchText) {
                await viewModel.searchQuery()
            }
        }
    }
    
    // Choose the content below the search bar.
    @ViewBuilder
    private var searchContent: some View {
        switch viewModel.state {
        case .idle:
            Text("Enter at least 3 characters to search.")
                .foregroundStyle(.secondary)
        case .loading:
            ProgressView("Searching…")
        case .empty:
            ContentUnavailableView("No products found", systemImage: "magnifyingglass",
                                   description: Text("Try another product name."))
        case .failed(let message):
            ContentUnavailableView("Search failed", systemImage: "exclamationmark.triangle",
                                   description: Text(message))
        case .results(let products):
            List(products) { product in
                // Open the selected product without fetching it again.
                NavigationLink {
                    ProductDetailView(product: product)
                } label: {
                    SearchCell(product: product)
                }
            }
            .listStyle(.plain)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField("Search products", text: $viewModel.searchText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            
            // Show the clear button only while the field has text.
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
    }
}

#Preview {
    ProductSearchView()
}
