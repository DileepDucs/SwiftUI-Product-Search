//
//  ProductSearchView.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import SwiftUI

struct ProductSearchView: View {
    
    @StateObject private var viewModel = ProductViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 2) {
                
                searchBar
                
                List(viewModel.searchItems) { product in
                    NavigationLink {
                        ProductDeatilView(product: product)
                    } label: {
                        SearchCell(product: product)
                    }
                }
                .listStyle(.plain)
                
            }
            .navigationTitle("Search Items")
            .navigationBarTitleDisplayMode(.inline)
            .task(id: viewModel.searchText) {
                await viewModel.searchQuery()
            }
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
            
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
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
