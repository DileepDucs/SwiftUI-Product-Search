//
//  SearchCell.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import SwiftUI

struct SearchCell: View {
    var product: Product
    var body: some View {
        
        HStack(spacing: 4) {
            productImage
    
            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .bold()
                    .lineLimit(1).truncationMode(.tail)
                Text("$\(product.price)")
                    .foregroundColor(.blue)
            }
            Spacer()
        }
        .overlay(alignment: .bottom) {
            Divider()
        }
    }
    
    private var productImage: some View {
        
        AsyncImage(url: URL(string: product.imageUrl)) { phase in
            switch phase {
            case .empty:
                ProgressView()
                
            case .success(let image):
                image
                    .resizable()
                    .scaledToFit()
                
            case .failure:
                Image(systemName: "photo")
                    .foregroundStyle(.secondary)
                
            @unknown default:
                EmptyView()
            }
        }
        .frame(width: 64, height: 64)
        .background(Color(red: 242/255,
                          green: 244/255,
                          blue: 247/255))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    SearchCell(product: Product(id: 1, imageUrl: "", title: "", description: "", price: 1.1))
}

