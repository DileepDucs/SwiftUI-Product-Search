//
//  ProductDetailView.swift
//  Search Autocomplete App
//
//  Created by Dileep Jaiswal on 21/12/26.
//

import SwiftUI

// Display the product passed from the results list.
struct ProductDetailView: View {
    
    let product: Product
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                productImage
                
                Text(product.title)
                    .font(.title)
                    .bold()
                
                Text(product.price, format: .currency(code: "USD"))
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
                
                Divider()
                
                Text("Description")
                    .font(.title2)
                    .bold()
                
                Text(product.description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
                
                Spacer()
            }
            .padding(20)
        }
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var productImage: some View {
        // Show progress while the image downloads.
        AsyncImage(url: URL(string: product.imageUrl)) { phase in
            switch phase {
            case .empty:
                ProgressView()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFit()
            // Use a placeholder if the image cannot load.
            case .failure:
                Image(systemName: "photo")
                    .foregroundStyle(.secondary)
            @unknown default:
                EmptyView()
            }
        }.frame(maxWidth: .infinity)
            .frame(height: 320)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    ProductDetailView(product: Product(id: 1, imageUrl: "", title: "", description: "", price: 2.5))
}
