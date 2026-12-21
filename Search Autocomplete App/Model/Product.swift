//
//  SearchItem.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import Foundation

struct Product: Decodable, Identifiable {
    let id: Int
    let imageUrl: String
    let title: String
    let description: String
    let price: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageUrl = "thumbnail"
        case title
        case description
        case price
    }
}

struct ProductResponse: Decodable {
    let products: [Product]
    let total: Int
}
