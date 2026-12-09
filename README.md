# GymsharkStoreApp

## Introduction 

A native iOS application built using SwiftUI that fetches product information from the Gymshark API and displays it in a clean, user-friendly shopping experience.
The project demonstrates MVVM architecture, dependency injection, asynchronous networking, image caching, error handling and automated testing.

## Features

### Product Listing

- Fetches product data from the Gymshark API.
- Displays product images, titles, colours, prices and stock availability.
- Displays product labels to indicate relevant product states.
- Supports searching products by title and colour.
- Supports pull-to-refresh.
- Handles loading, empty and error states.

### Product Details

- Displays additional product information.
- Provides an image carousel.
- Displays product prices and comparison prices where available.
- Supports product size selection.
- Clearly indicates available and unavailable sizes.
- Renders HTML product descriptions as formatted text.

### Image Handling

- Asynchronous image loading.
- Handles missing, invalid and unavailable image URLs.
- Validates HTTP responses and image MIME types.
- Validates image data before displaying it.
- Uses **NSCache** to cache downloaded images and reduce unnecessary network requests.

## Screenshots

| Home Screen | Product Details | Search Results |
| :---: | :---: | :---: |
| <img src="Screenshots/homeScreen.png" width="120"> | <img src="Screenshots/productDetails.png" width="120"> | <img src="Screenshots/searchResults.png" width="120"> |
| Browse products | View product information | Search by title or colour |



## Requirements

- Xcode 17.6 or later.
- iOS 17.0 or later (uses `ContentUnavailableView`, introduced in iOS 17).

## Architecture

The application follows the **Model-View-ViewModel (MVVM)** architecture.

```
View -> ViewModel -> ProductRepository -> APIClient -> NetworkManager -> URLSession
```

- **Model:** Represents product data and API responses.
- **View:** SwiftUI views responsible for displaying the product list and product details.
- **ViewModel:** Handles presentation logic, searching, filtering, loading and error states.
- **Repository:** Abstracts product data retrieval.
- **NetworkManager:** Handles HTTP requests and response validation.
- **ImageLoader:** Handles image downloading, validation and caching.

### Dependency Injection

Each layer depends on a protocol rather than a concrete type, so every layer can be tested with a fake of the layer below it. This keeps components loosely coupled and independently testable.

## Technologies

- Swift
- SwiftUI
- MVVM
- async/await
- URLSession
- Codable
- NSCache
- XCTest
- XCUITest
- HTML to AttributedString conversion

## API

Product data is retrieved from:

[Gymshark Product API](https://cdn.develop.gymshark.com/training/mock-product-responses/algolia-example-payload.json)

## Testing

The project includes automated unit and UI tests to verify core application behaviour.

### Unit Tests

- **ProductListViewModel:** product loading, refreshing, searching, filtering, error handling, cancellation and retry behaviour.
- **ProductDetailViewModel:** product information, labels, size availability and selection rules.
- **APIClient:** JSON decoding, empty data, malformed JSON and error propagation.
- **NetworkManager:** HTTP success and failure responses, invalid responses, network errors and cancellation.
- **ImageLoader:** image downloading, MIME type validation, invalid and empty image data, caching and cache clearing.
- **HTMLConverter:** HTML tags removed, line breaks, stray markup and real product descriptions.

Test data comes from `ProductSample.json`, a trimmed copy of the API payload with five products. Mocks (`MockProductRepository`, `MockNetworkManager`, `MockNetworking`) replace each layer's dependency.
### UI Tests

- Product list rendering and product information.
- Product search and clearing search.
- Empty search results.
- Navigation between product list and detail screens.
- Product information and description.
- Available and unavailable size selection.

Tests were used throughout development to validate expected behaviour and identify regressions.

## How to Run

1. Clone the repository.
2. Open `GymsharkStoreApp.xcodeproj` in Xcode.
3. Select an iOS simulator or compatible device.
4. Build and run the application.

No additional API configuration is required.

## AI Tools Usage

I used Claude as a pair-programming assistant throughout the project.

**What I used it for**

- Reviewing code structure and suggesting improvements, for example separating `loadProducts` and `refreshProducts` and handling cancellation.
- Drafting test scaffolding and edge cases for the view models, `APIClient`, `NetworkManager`, `ImageLoader` and the HTML converter.
- Debugging Git, Xcode project and Swift concurrency problems.
- Investigating console warnings such as `AttributeGraph: cycle detected`.

**Where it helped**

- Quickly surfacing edge cases I might have missed, such as cancellation, empty responses and status code boundaries.
- Explaining errors and suggesting fixes.
- Exploring different approaches to testing and dependency injection.

**Where I took a different approach or corrected it**

- Some suggestions didn't match my implementation. For example, it initially misunderstood how loadProducts behaved until I provided the actual implementation. One suggestion also led to my test target being deleted, which I restored using Git.
- I checked test expectations against my real sample data and fixed the counts it assumed.
- I evaluated suggestions before adopting them, for example retaining hasLoaded, and verified changes by running the application, automated tests and manual checks, including dark mode and broken image URLs.
- ProductDetailView initially had its own state rather than using ProductDetailViewModel. I identified this while checking the implementation against the brief and connected the view to its view model myself, resolving the resulting compile errors and ensuring the size-selection rules covered by unit tests were also used by the screen.

AI suggestions were treated as guidance rather than accepted without evaluation. I remained responsible for the implementation, technical decisions and final verification.

