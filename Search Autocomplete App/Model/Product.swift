//
//  Product.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import Foundation

// SwiftUI uses the product ID to track each row.
struct Product: Decodable, Identifiable {
    let id: Int
    let imageUrl: String
    let title: String
    let description: String
    let price: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        // The API calls the product image “thumbnail”.
        case imageUrl = "thumbnail"
        case title
        case description
        case price
    }
}

// The API wraps matches and the total count in one object.
struct ProductResponse: Decodable {
    let products: [Product]
    let total: Int
}
