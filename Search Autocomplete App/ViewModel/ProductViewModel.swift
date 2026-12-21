//
//  SearchViewModel.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import Foundation
import Combine

@MainActor
final class ProductViewModel: ObservableObject {
    
    @Published var searchText = ""
    @Published var errorMessage: String?
    @Published var isLoading = true
    @Published private(set) var searchItems: [Product] = []
    
    private let productService = ProductService()
    
    
    func searchQuery() async {
        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        searchItems = []
        guard search.count >= 3 else { return }
        isLoading = true
        errorMessage = nil
        do {
            let result = try await productService.searchProducts(query: search)
            guard !Task.isCancelled else { return }
            searchItems = result
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
}
