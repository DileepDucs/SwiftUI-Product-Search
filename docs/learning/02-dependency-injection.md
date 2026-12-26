# 02. Dependency Injection (DI) in Swift

[← Previous: Protocols](01-protocols.md) | [Back to README](../../README.md)

## 1. What is Dependency Injection?

Dependency Injection is a design technique where an object
receives its dependencies from outside instead of creating
them internally.

## 2. What is a Dependency?

When one class needs another object to perform its work,
that object is called a dependency.

In our project:

- ProductViewModel depends on a product search service.
- ProductService depends on URLSession.

## 3. Without Dependency Injection

```swift
final class ProductViewModel {

    private let service = ProductService()
}
```

Here, ProductViewModel creates its own dependency.

### Problems

- Tight coupling.
- Difficult to replace the service.
- Difficult to inject test data.
- Less flexibility.

## 4. With Dependency Injection

```swift
final class ProductViewModel {

    private let service: any ProductSearching

    init(service: any ProductSearching = ProductService()) {
        self.service = service
    }
}
```

Now the caller can supply the dependency.

### Production

```swift
let viewModel = ProductViewModel()
```

### Unit Testing

```swift
let viewModel = ProductViewModel(
    service: StubProductService()
)
```

## 5. Real Example from ProductService

```swift
final class ProductService {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }
}
```

This simplified example demonstrates initializer injection.

### Default Session

```swift
let service = ProductService()
```

Uses URLSession.shared.

### Custom Session

```swift
let configuration = URLSessionConfiguration.ephemeral
configuration.timeoutIntervalForRequest = 15

let session = URLSession(configuration: configuration)

let service = ProductService(session: session)
```

We can change the networking configuration without
modifying ProductService.

## 6. Types of Dependency Injection

### A. Initializer Injection

Dependencies are passed through the initializer.

```swift
final class ProductViewModel {

    private let service: any ProductSearching

    init(service: any ProductSearching) {
        self.service = service
    }
}
```

**Benefits**

- Dependency is available during object creation.
- Supports immutable properties using let.
- Prevents missing required dependencies.

**Recommended for required dependencies.**

### B. Property Injection

Dependencies are assigned through properties.

```swift
final class ProductViewModel {
    var service: (any ProductSearching)?
}

let viewModel = ProductViewModel()
viewModel.service = ProductService()
```

**Benefits**

- Dependency can be changed after initialization.
- Useful for optional dependencies.

**Limitation**

The dependency may be missing when needed.

### C. Method Injection

Dependencies are passed as method parameters.

```swift
func search(
    query: String,
    service: any ProductSearching
) async throws -> [Product] {

    try await service.searchProducts(query: query)
}
```

**Benefit**

Useful when a dependency is required only for a
specific operation.

## 7. Architecture Diagram

```mermaid
flowchart TD
    A[App] -->|Injects ProductService| B[ProductViewModel]
    C[Unit Tests] -->|Injects StubProductService| B
    B --> D[ProductSearching Protocol]
    E[ProductService] -.->|Conforms to| D
    F[StubProductService] -.->|Conforms to| D
    E --> G[Remote API]
    F --> H[Predefined Data]
```

## 8. Benefits of Dependency Injection

| Benefit | Explanation |
|---|---|
| Loose Coupling | Reduces dependency on concrete implementations when combined with abstractions |
| Testability | Allows injection of mock or stub services |
| Flexibility | Allows different implementations |
| Maintainability | Makes dependencies easier to manage |
| Reusability | Allows the same component to work in different scenarios |
| Configuration | Supports custom configurations without changing business logic |

## 9. Dependency Injection vs Dependency Inversion

| Dependency Injection | Dependency Inversion |
|---|---|
| Design technique | SOLID design principle |
| Explains how dependencies are supplied | Explains what modules should depend on |
| Can work without protocols | Encourages dependency on abstractions |
| Example: Passing URLSession | Example: Depending on ProductSearching |

## 10. Interview Questions

### Why did you use Dependency Injection?

I used Dependency Injection to make my ViewModel
more flexible and testable. It allows me to inject
a real service in production and a stub service during
unit testing.

### Can we use Dependency Injection without protocols?

Yes. Injecting URLSession through the ProductService
initializer is an example of Dependency Injection
without defining a custom protocol.

### Which type of Dependency Injection do you prefer?

I prefer initializer injection for required dependencies
because it ensures the object has everything it needs
when it is created.

It also supports immutability using let.

### Is Dependency Injection a SOLID principle?

No. Dependency Injection is a technique that can help
implement the Dependency Inversion Principle.

### Why use a default parameter in the initializer?

```swift
init(session: URLSession = .shared)
```

It provides a convenient default for production while
allowing callers to inject a custom session when needed.

## 11. Quick Revision

| Concept | Remember |
|---|---|
| Dependency | An object required by another object |
| Dependency Injection | Supply dependencies from outside |
| Initializer Injection | Pass during object creation |
| Property Injection | Assign after object creation |
| Method Injection | Pass during a method call |
| Dependency Inversion | Depend on abstractions |

## 12. Practical Exercise

- Create a stub that returns an empty product list.
- Create another stub that throws a network error.
- Inject both into ProductViewModel separately.
- Write unit tests for both scenarios.
- Inject a custom URLSession with a different timeout.
