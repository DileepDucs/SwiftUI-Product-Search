# 03. MVVM Architecture in SwiftUI

[← Previous: Dependency Injection](02-dependency-injection.md) | [Back to README](../../README.md)

## 1. What is MVVM?

MVVM stands for Model-View-ViewModel.

It is an architectural pattern that separates UI,
presentation logic and data responsibilities.

| Component | Responsibility |
|---|---|
| Model | Represents data |
| View | Displays UI and captures user interactions |
| ViewModel | Manages UI state and presentation logic |
| Service | Handles networking and data fetching |

## 2. Why do we need MVVM?

Imagine handling everything inside a SwiftUI View.

- API calls
- JSON decoding
- Input validation
- Error handling
- Search debouncing
- Loading state
- UI rendering

As the application grows, the View becomes difficult
to maintain, reuse and test.

MVVM separates these responsibilities.

## 3. MVVM in Our Project

| File | Responsibility |
|---|---|
| Product.swift | Product data |
| ProductResponse.swift | API response structure |
| ProductSearchView.swift | Search UI |
| ProductViewModel.swift | Search logic and UI state |
| ProductService.swift | API communication |
| ProductRowView.swift | Individual product UI |

The following examples are simplified for learning.

## 4. Model

The Model represents application data.

```swift
struct Product: Decodable, Identifiable {
    let id: Int
    let title: String
    let price: Double
}
```

### Responsibilities

- Represent product information.
- Support JSON decoding.
- Provide data to other components.

### Why Decodable?

It allows JSON data to be converted into Swift objects.

### Why Identifiable?

It provides a stable identity that SwiftUI can use
to identify individual products in a List.

## 5. View

The View displays the UI and captures user interactions.

```swift
struct ProductSearchView: View {

    @StateObject private var viewModel = ProductViewModel()

    @State private var query = ""

    var body: some View {
        NavigationStack {
            List(viewModel.products) { product in
                Text(product.title)
            }
            .searchable(text: $query)
            .task(id: query) {
                await viewModel.search(query: query)
            }
        }
    }
}
```

### Responsibilities

- Display search results.
- Capture user input.
- Trigger ViewModel actions.
- Display loading, empty and error states.

The View doesn't need to know how the API works.

## 6. ViewModel

The ViewModel manages presentation logic and UI state.

```swift
@MainActor
final class ProductViewModel: ObservableObject {

    @Published private(set) var products: [Product] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let service: any ProductSearching

    init(service: any ProductSearching = ProductService()) {
        self.service = service
    }

    func search(query: String) async {

        guard query.count >= 3 else {
            products = []
            errorMessage = nil
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let results = try await service.searchProducts(
                query: query
            )

            try Task.checkCancellation()
            products = results

        } catch {
            guard !Task.isCancelled else { return }

            products = []
            errorMessage = error.localizedDescription
        }
    }
}
```

This simplified example focuses on MVVM.
Debouncing and overlapping request management are
covered separately.

### Responsibilities

- Validate search input.
- Coordinate API requests.
- Manage loading state.
- Handle errors.
- Update search results.
- Prepare data for the View.

## 7. Service

The Service handles communication with the data source.

```swift
protocol ProductSearching {
    func searchProducts(
        query: String
    ) async throws -> [Product]
}
```

```swift
final class ProductService: ProductSearching {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchProducts(
        query: String
    ) async throws -> [Product] {

        // Build URL
        // Perform network request
        // Validate HTTP response
        // Decode JSON
        // Return products

        // Implementation omitted for brevity
        fatalError("Illustrative example only")
    }
}
```

### Responsibilities

- Construct API URLs.
- Execute network requests.
- Validate HTTP responses.
- Decode JSON.
- Return data or throw errors.

The Service doesn't need to know about the UI.

## 8. MVVM Architecture Diagram

```mermaid
flowchart TD
    A[User] -->|Types search query| B[ProductSearchView]
    B -->|Search action| C[ProductViewModel]
    C -->|Calls through| D[ProductSearching]
    E[ProductService] -.->|Conforms to| D
    E -->|HTTP Request| F[DummyJSON API]
    F -->|JSON Response| E
    E -->|Products| C
    C -->|Published State| B
    B -->|Displays results| A
```

## 9. How Data Flows in MVVM

Suppose the user searches for "iPhone".

1. User enters iPhone in the search field.
2. SwiftUI detects the query change.
3. The View triggers the ViewModel's search method.
4. The ViewModel validates the query.
5. The ViewModel calls the search service.
6. ProductService sends an API request.
7. The API returns a JSON response.
8. ProductService decodes JSON into Product objects.
9. The ViewModel updates its published properties.
10. SwiftUI refreshes the affected UI.

## 10. Important SwiftUI Property Wrappers

| Property Wrapper | Purpose |
|---|---|
| @State | Manages local View state |
| @StateObject | Creates and owns an ObservableObject |
| @ObservedObject | Observes an externally supplied ObservableObject |
| @Published | Publishes property changes |
| @Binding | Provides read and write access to state owned elsewhere |
| @EnvironmentObject | Accesses an ObservableObject supplied through the environment |

### Why @StateObject?

```swift
@StateObject private var viewModel = ProductViewModel()
```

SwiftUI preserves the ViewModel instance across View
updates while the View's identity remains the same.

### Why @Published?

```swift
@Published var products: [Product] = []
```

When products changes, observing SwiftUI views are
notified so they can update.

### Why @MainActor?

```swift
@MainActor
final class ProductViewModel: ObservableObject {
}
```

It isolates the ViewModel's state and methods to the
main actor, helping ensure safe UI state updates.

### Why private(set)?

```swift
@Published private(set) var products: [Product] = []
```

Other components can read products, but only the
ViewModel can modify it directly.

This improves encapsulation.

## 11. Benefits of MVVM

### 1. Separation of Concerns

Each component has a clearly defined responsibility.

- View handles UI.
- ViewModel handles presentation logic.
- Model represents data.
- Service handles networking.

**Benefit:** Easier to understand and maintain code.

### 2. Testability

We can test ViewModel logic without launching the UI.

```swift
let viewModel = ProductViewModel(
    service: StubProductService()
)
```

We can test:

- Minimum search length.
- Successful search results.
- Empty responses.
- Network failures.
- Request cancellation.

**Benefit:** Faster and more predictable unit tests.

### 3. Reusability

The same ProductViewModel can be reused across
different UI implementations when their requirements match.

For example:

- iOS product search screen.
- tvOS product search screen.
- Different search result layouts.

**Benefit:** Reduces duplicate logic.

### 4. Maintainability

Suppose the API endpoint changes.

We can update ProductService without changing
the View or ViewModel, provided the service contract
remains unchanged.

**Benefit:** Changes remain isolated.

### 5. Scalability

As the application grows, we can introduce additional
components when needed.

- Repository
- Use Case
- Cache Manager
- Analytics Service
- Coordinator

**Benefit:** Makes complex features easier to organise.

### 6. Reactive UI Updates

```swift
@Published private(set) var products: [Product] = []
```

SwiftUI observes state changes and updates the
affected UI automatically.

**Benefit:** Reduces manual UI synchronisation.

## 12. MVC vs MVVM

| Feature | MVC | MVVM |
|---|---|---|
| Full Form | Model View Controller | Model View ViewModel |
| Presentation Logic | Typically Controller | ViewModel |
| UI Updates | Often imperative | State-driven in SwiftUI |
| Unit Testing | Can require additional separation | Presentation logic is easier to isolate |
| Common Risk | Massive View Controller | Massive ViewModel |
| SwiftUI Integration | Possible | Natural fit |

## 13. Disadvantages of MVVM

- Additional files and abstractions.
- More setup for small features.
- ViewModels can become too large.
- Multiple independent state properties can become inconsistent.
- Unnecessary abstractions can increase complexity.

## 14. How to Avoid a Massive ViewModel

Move responsibilities into dedicated components
when complexity grows.

| Responsibility | Component |
|---|---|
| Networking | Service |
| Data source selection | Repository |
| Complex business rules | Use Case |
| Navigation | Coordinator or Router |
| Caching | Cache Manager |
| Analytics | Analytics Service |
| UI State | ViewModel |

## 15. Interview Questions

### Why did you choose MVVM for this project?

I chose MVVM because it separates UI from presentation
logic and works well with SwiftUI's state-driven approach.

It also makes the search logic easier to test,
maintain and reuse.

### What is the difference between Model and ViewModel?

The Model represents data, while the ViewModel prepares
and manages that data for the View.

### Should the ViewModel make API calls directly?

The ViewModel can initiate API requests, but the actual
networking implementation should be delegated to a
service or repository.

### Should the ViewModel import SwiftUI?

Ideally, the ViewModel should remain independent of
SwiftUI whenever possible.

Foundation and Combine are sufficient for many
ObservableObject-based ViewModels.

### Why use @MainActor on ViewModel?

Because the ViewModel manages UI-related state.
Main actor isolation helps prevent unsafe concurrent
access to that state.

### What is the difference between @StateObject
### and @ObservedObject?

@StateObject is used when the View owns the object.

@ObservedObject is used when the object is supplied
by another component.

### Can MVVM work without Combine?

Yes. Starting with iOS 17, Swift's Observation framework
provides the @Observable macro as an alternative.

MVVM can also work with callbacks, delegates or other
state observation mechanisms.

### How do you test a ViewModel?

I inject a stub service through the initializer,
perform an action and verify the resulting state.

This allows me to test different scenarios without
depending on a real API.

### How do you prevent a Massive ViewModel?

I move networking, caching, analytics and complex
business logic into separate components.

The ViewModel focuses on presentation logic and UI state.

### Is a Repository mandatory in MVVM?

No. A simple service is sufficient for many applications.

A repository becomes useful when managing multiple
data sources, caching or offline support.

## 16. Quick Revision

| Component | Remember |
|---|---|
| Model | Represents data |
| View | Displays data |
| ViewModel | Manages state and presentation logic |
| Service | Fetches data |
| Protocol | Defines a contract |
| Dependency Injection | Supplies dependencies |
| @Published | Publishes changes |
| @StateObject | Owns an observable object |
| @ObservedObject | Observes an existing object |
| @MainActor | Isolates UI-related state |

## 17. Practical Exercises

- Add a loading indicator.
- Add an empty results screen.
- Add a retry button.
- Inject a stub service.
- Write ViewModel unit tests.
- Replace multiple state properties with a single
  SearchState enum.
- Explore migrating ObservableObject to @Observable.
