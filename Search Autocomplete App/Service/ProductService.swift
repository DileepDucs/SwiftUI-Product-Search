//
//  ProductService.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import Foundation


// Tests can supply a stub instead of calling DummyJSON.
protocol ProductSearching {
    func searchProducts(query: String) async throws -> [Product]
}

final class ProductService: ProductSearching {
    
    private let session: URLSession
    private let baseURL = "https://dummyjson.com/products/search"
    
    // MARK: - Initializer
    // Use the shared session unless a caller supplies one.
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func searchProducts(query: String) async throws -> [Product] {
        // Let URLComponents encode the search term.
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        guard let url = components?.url else {
            throw URLError(.badURL)
        }
        
        // Wait for the response without blocking the UI.
        let (data, response) = try await session.data(from: url)
        
        // Only decode successful HTTP responses.
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        // Extract products from the response wrapper.
        let result = try JSONDecoder().decode(
            ProductResponse.self,
            from: data
        )
        return result.products
    }
}

