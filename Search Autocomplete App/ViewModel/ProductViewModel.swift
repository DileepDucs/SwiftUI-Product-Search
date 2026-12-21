import Foundation
import Combine

@MainActor
final class ProductViewModel: ObservableObject {
    // The screen displays one search state at a time.
    enum State {
        case idle, loading, empty
        case results([Product])
        case failed(String)
    }

    // The search field writes directly to this value.
    @Published var searchText = ""
    @Published private(set) var state: State = .idle

    private let service: any ProductSearching
    private let debounce: Duration

    // Use the live service when the app creates the model.
    convenience init() {
        self.init(service: ProductService())
    }

    init(service: any ProductSearching, debounce: Duration = .milliseconds(300)) {
        self.service = service
        self.debounce = debounce
    }

    // SwiftUI cancels the previous task when the search text changes.
    func searchQuery() async {
        // Ignore surrounding whitespace when counting characters.
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        // Short queries clear previous results and errors.
        guard query.count >= 3 else {
            state = .idle
            return
        }

        state = .loading
        do {
            // Wait for typing to pause before sending a request.
            try await Task.sleep(for: debounce)
            try Task.checkCancellation()
            let products = try await service.searchProducts(query: query)
            try Task.checkCancellation()
            // Distinguish no matches from a failed request.
            state = products.isEmpty ? .empty : .results(products)
        } catch {
            // A superseded search should never display an error.
            guard !Task.isCancelled else { return }
            state = .failed(error.localizedDescription)
        }
    }
}
