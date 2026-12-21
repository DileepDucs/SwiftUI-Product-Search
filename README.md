# SwiftUI Product Search

Search the [DummyJSON product catalog](https://dummyjson.com/products) and tap a result to see its image, USD price, and description.

| Search results | Product details | [Watch the demo (MP4)](docs/media/demo.mp4) |
| :---: | :---: | :---: |
| <img src="docs/media/search.png" width="230" alt="Search results for apple"> | <img src="docs/media/details.png" width="230" alt="MacBook Pro price and description"> | [<img src="docs/media/demo.gif" width="230" alt="Animated preview of the app">](docs/media/demo.mp4) |

## Run locally

Open `Search Autocomplete App.xcodeproj` in Xcode, select an iOS 26.5 or newer simulator, and press **⌘R**. Live searches and images require internet access. No API key is needed.

## How search works

1. `ProductSearchView` starts a SwiftUI task whenever the text changes. SwiftUI cancels the previous task.
2. `ProductViewModel` trims whitespace and waits for at least three characters. A 300 ms pause keeps rapid typing from sending a request for every keystroke.
3. `ProductService` sends the query to `/products/search?q=…`, checks the HTTP status, and decodes the response.
4. The view shows results, an empty message, or an error. Clearing the field restores the search prompt.

## Check the behavior

In Xcode’s Test navigator, run `ProductSearchTests`. The tests use a stub service and work offline.

For a quick manual check, type **phone**, tap a result, return to search, and clear the field. Try **zzzzzzzz** to check the no-results message.
