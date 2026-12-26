# 01. Understanding Protocols in Swift

[← Back to README](../../README.md)

## What is a Protocol?

A protocol defines what a type must do.
The conforming class or struct decides how to do it.

## Example from this project

```swift
protocol ProductSearching {
    func searchProducts(query: String) async throws -> [Product]
}
```

```swift
final class ProductService: ProductSearching {

    func searchProducts(query: String) async throws -> [Product] {
        // Network request and JSON decoding
        // Implementation omitted for brevity
    }
}
```

Here, ProductService conforms to ProductSearching
by implementing its required method.

## Why do we need a Protocol?

### Without Protocol

```swift
final class ProductViewModel {
    private let service = ProductService()
}
```

Problems:

- Tight coupling with ProductService.
- Difficult to replace the networking service.
- Difficult to test without real API calls.

### With Protocol

```swift
final class ProductViewModel {
    private let service: any ProductSearching

    init(service: any ProductSearching = ProductService()) {
        self.service = service
    }
}
```

The ViewModel can now work with different implementations
of ProductSearching.

## Architecture

```mermaid
flowchart TD
    A[ProductViewModel] -->|Depends on| B[ProductSearching Protocol]
    C[ProductService] -.->|Conforms to| B
    D[StubProductService] -.->|Conforms to| B
    E[LocalProductService] -.->|Conforms to| B
    C --> F[Remote API]
    D --> G[Test Data]
    E --> H[Local Database]
```

LocalProductService is a possible future implementation.

## Benefits of Using Protocols

### 1. Abstraction

The ViewModel only needs to know how to search for products.

```swift
let products = try await service.searchProducts(query: "iPhone")
```

It doesn't need to know about URL creation, networking,
HTTP status codes or JSON decoding.

**Benefit:** Hides implementation details.

### 2. Loose Coupling

```swift
// Tight coupling
private let service = ProductService()

// Loose coupling
private let service: any ProductSearching
```

The ViewModel depends on the protocol and can work with
different service implementations.

**Benefit:** Reduces dependency on concrete classes.

### 3. Dependency Injection

Dependencies can be supplied from outside the ViewModel.

```swift
init(service: any ProductSearching) {
    self.service = service
}
```

```swift
let viewModel = ProductViewModel(service: ProductService())
```

**Benefit:** The caller controls which service is used.

### 4. Testability

We can create a stub service to return predefined data.

```swift
struct StubProductService: ProductSearching {

    func searchProducts(query: String) async throws -> [Product] {
        return []
    }
}
```

```swift
let viewModel = ProductViewModel(service: StubProductService())
```

This example helps us test the empty search results state
without making a network request.

Other test scenarios include:

- Successful API response
- Empty search results
- Network failure
- Request cancellation

**Benefit:** Faster and more predictable unit tests.

### 5. Flexibility

Suppose we want to support offline product searches
in the future.

```swift
// Remote API
let remoteVM = ProductViewModel(service: ProductService())

// Future local database implementation
let localVM = ProductViewModel(service: LocalProductService())
```

Both services would conform to ProductSearching.

**Benefit:** We can replace the data source without
changing the ViewModel's search logic.

### 6. Dependency Inversion Principle (SOLID)

High-level and low-level modules should depend on abstractions.

| Component | Responsibility |
|---|---|
| ProductViewModel | High-level business logic |
| ProductSearching | Abstraction |
| ProductService | Low-level networking implementation |

**Benefit:** Keeps business logic independent of networking details.

## Quick Revision

| Concept | Remember |
|---|---|
| Abstraction | Hide complexity |
| Loose Coupling | Reduce dependency |
| Dependency Injection | Pass dependencies |
| Testability | Supply test data |
| Flexibility | Replace implementations |
| Dependency Inversion | Depend on abstractions |

## Interview Questions

### Why did you use a protocol in this project?

I used a protocol to keep the ViewModel independent
of the networking implementation. It allows me to inject
different services, write unit tests without real API calls,
and change the data source without affecting the ViewModel's
business logic.

### What is protocol conformance?

A class, struct or enum conforms to a protocol when it
satisfies all its requirements.

### Can we achieve Dependency Injection without a protocol?

Yes. We can inject a concrete class directly.
Protocols make it easier to supply alternative implementations.

### Does creating a protocol automatically achieve loose coupling?

No. The consuming component must also depend on the abstraction
to benefit from it.

### Should we create a protocol for every class?

No. Protocols are useful when we need abstraction,
multiple implementations, testability or clear boundaries
between components.

## Practical Exercise

1. Create a stub service that returns an empty array.
2. Create another stub that throws a network error.
3. Inject both services into ProductViewModel separately.
4. Verify the empty and error states using XCTest.
