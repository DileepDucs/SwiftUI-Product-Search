# SwiftUI Product Search

SwiftUI Product Search is an iOS app that searches the [DummyJSON product catalog](https://dummyjson.com/products) as you type. Browse matching products by thumbnail, name, and price, then tap a result to see a larger image and the full description.

| Search results | Product details | [Watch the demo (MP4)](docs/media/demo.mp4) |
| :---: | :---: | :---: |
| <img src="docs/media/search.png" width="230" alt="Search results for apple"> | <img src="docs/media/details.png" width="230" alt="MacBook Pro price and description"> | [<img src="docs/media/demo.gif" width="230" alt="Animated preview of the app">](docs/media/demo.mp4) |

## Try a search

Type **apple** to see the results shown above. Search starts after three characters, so you don’t need to press Return. Tap **Apple MacBook Pro** to see its details, then go back and tap **×** to clear the search.

The app shows a progress indicator while searching. If the list is empty, a message tells you whether no products matched or the search failed.

## Run locally

Open `Search Autocomplete App.xcodeproj` in Xcode, select an iOS 26.5 or newer simulator, and press **⌘R**. Live searches and images require internet access. No API key is needed.

## How search works

The app uses **SwiftUI** and the **Model–View–ViewModel (MVVM)** pattern. The view displays the current search state, the view model manages timing and results, and a separate service handles network requests.

1. `ProductSearchView` starts a SwiftUI task whenever the text changes. SwiftUI cancels the previous task.
2. `ProductViewModel` trims whitespace and waits for at least three characters. A 300 ms pause keeps rapid typing from sending a request for every keystroke.
3. `ProductService` uses `URLSession` and `async/await` to request `/products/search?q=…`. It checks the HTTP status and uses `JSONDecoder` to turn the response into `Product` values.
4. The view shows results, an empty message, or an error. Clearing the field restores the search prompt.

## 📚 Learning Notes

This project also serves as a practical learning resource
for understanding Swift and SwiftUI concepts through
real-world examples and interview questions.

| # | Topic | Key Concepts |
|---|---|---|
| 01 | [Protocols](docs/learning/01-protocols.md) | Abstraction, Loose Coupling, Dependency Injection, Testability, SOLID |
| 02 | [Dependency Injection](docs/learning/02-dependency-injection.md) | Initializer, Property and Method Injection, DI vs DIP |
| 03 | [MVVM Architecture](docs/learning/03-mvvm.md) | Separation of Concerns, Data Flow, State Management, Testability |

## Check the behavior

In Xcode’s Test navigator, run `ProductSearchTests`. These XCTest tests use a stub service to check query length, empty results, error recovery, and cancellation without an internet connection.

For a quick manual check, type **phone**, tap a result, return to search, and clear the field. Try **zzzzzzzz** to check the no-results message.
