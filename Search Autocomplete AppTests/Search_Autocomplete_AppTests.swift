import XCTest
@testable import Search_Autocomplete_App

@MainActor
// Record requests and return a controlled response offline.
private final class StubService: ProductSearching {
    var queries: [String] = []
    var response: Result<[Product], URLError> = .success([])

    func searchProducts(query: String) async throws -> [Product] {
        queries.append(query)
        return try response.get()
    }
}

final class ProductSearchTests: XCTestCase {
    @MainActor
    func testShortQueryClearsErrorWithoutAnotherRequest() async {
        let service = StubService()
        service.response = .failure(URLError(.notConnectedToInternet))
        let model = ProductViewModel(service: service, debounce: .zero)
        model.searchText = "phone"
        await model.searchQuery()
        guard case .failed = model.state else { return XCTFail("Expected error") }

        // Only two characters remain after trimming.
        model.searchText = " ab "
        await model.searchQuery()
        XCTAssertEqual(service.queries, ["phone"])
        guard case .idle = model.state else { return XCTFail("Expected idle") }
    }

    @MainActor
    func testTrimmedThreeCharacterQueryReturnsEmptyState() async {
        let service = StubService()
        let model = ProductViewModel(service: service, debounce: .zero)
        // Three characters meet the minimum length.
        model.searchText = " pen "
        await model.searchQuery()
        XCTAssertEqual(service.queries, ["pen"])
        guard case .empty = model.state else { return XCTFail("Expected no matches") }
    }

    @MainActor
    func testCancelledSearchSkipsRequestAndNextSearchShowsResults() async {
        let service = StubService()
        let pen = Product(id: 1, imageUrl: "", title: "Pencil", description: "", price: 2)
        service.response = .success([pen])
        let model = ProductViewModel(service: service)
        model.searchText = "pen"
        let task = Task { await model.searchQuery() }
        // Give the search task a chance to start before cancellation.
        await Task.yield()
        task.cancel()
        await task.value
        model.searchText = "pencil"
        await model.searchQuery()
        XCTAssertEqual(service.queries, ["pencil"])
        guard case .results(let products) = model.state else { return XCTFail("Expected results") }
        XCTAssertEqual(products.first?.id, pen.id)
    }
}
