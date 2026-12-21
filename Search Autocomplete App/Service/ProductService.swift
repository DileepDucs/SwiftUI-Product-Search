//
//  ProductService.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import Foundation
import Combine

final class ProductService {
    
    private let session: URLSession
    private let baseURL = "https://dummyjson.com/products/search"
    
    // MARK: - Initializer
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func searchProducts(query: String) async throws -> [Product] {
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        guard let url = components?.url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let result = try JSONDecoder().decode(
            ProductResponse.self,
            from: data
        )
        return result.products
    }
}

