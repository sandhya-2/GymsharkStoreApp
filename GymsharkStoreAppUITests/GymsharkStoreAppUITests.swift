//
//  GymsharkStoreAppUITests.swift
//  GymsharkStoreAppUITests
//
//  Created by Sandhya on 07/12/2026.
//

import XCTest

final class GymsharkStoreAppUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Launch

    func testAppNotNil() {

        let app = XCUIApplication()
        app.launch()

        XCTAssertNotNil(app)
        XCTAssertTrue(app.exists)
    }

    // MARK: - Product List

    /// Verifies that the product list displays the navigation title.
    func test_ProductList_DisplaysNavigationTitle() {
        app = XCUIApplication()
        XCTAssertTrue(
            app.navigationBars["Gymshark"]
                .waitForExistence(timeout: 10)
        )
    }

    /// Verifies that the total number of products is displayed.
    func test_ProductList_DisplaysProductCount() {
        app = XCUIApplication()
        let productCount = app.staticTexts.matching(
            NSPredicate(
                format: "label MATCHES %@",
                "\\d+ products?"
            )
        ).firstMatch

        XCTAssertTrue(
            productCount.waitForExistence(timeout: 10)
        )

        XCTAssertEqual(productCount.label, "60 products")
    }

    /// Verifies that product cards are displayed.
    func test_ProductList_DisplaysProducts() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(
                format: "label CONTAINS %@",
                "Speed Leggings"
            )
        ).firstMatch

        XCTAssertTrue(
            product.waitForExistence(timeout: 10)
        )
    }

    /// Verifies that product cards display the correct information.
    func test_ProductList_DisplaysProductInformation() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(
                format: "label CONTAINS %@",
                "Speed Leggings"
            )
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))

        XCTAssertTrue(product.label.contains("Speed Leggings"))
        XCTAssertTrue(product.label.contains("Navy"))
        XCTAssertTrue(product.label.contains("£10.00"))
        XCTAssertTrue(product.label.contains("In Stock"))
    }

    // MARK: - Product Search

    /// Verifies that products can be searched by colour.
    func test_ProductList_SearchesProductsByColour() {
        app = XCUIApplication()
        let searchField = app.searchFields["Search products or colours"]

        XCTAssertTrue(searchField.waitForExistence(timeout: 10))

        searchField.tap()
        searchField.typeText("yellow")

        let product = app.buttons.matching(
            NSPredicate(
                format: "label CONTAINS[cd] %@",
                "yellow"
            )
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))
    }

    /// Verifies that clearing the search restores the full product list.
    func test_ProductList_ClearsSearch() {
        app = XCUIApplication()
        let searchField = app.searchFields["Search products or colours"]

        XCTAssertTrue(searchField.waitForExistence(timeout: 10))

        searchField.tap()
        searchField.typeText("blue")

        let clearButton = searchField.buttons["Clear text"]
        XCTAssertTrue(clearButton.waitForExistence(timeout: 5))
        clearButton.tap()
        
        app.buttons["close"].firstMatch.tap()

        // Verify original product count is restored

        let productCount = app.staticTexts.matching(
            NSPredicate(format: "label MATCHES %@", "\\d+ products?")
        ).firstMatch

        XCTAssertTrue(productCount.waitForExistence(timeout: 10))
        XCTAssertEqual(productCount.label, "60 products")

    }
    
    // MARK: - Product Navigation

    /// Verifies that selecting a product navigates to its detail screen.
    func test_ProductDetail_NavigatesToProductDetails() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Speed Leggings")
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))

        product.tap()

        XCTAssertTrue(
            app.navigationBars["Product Details"]
                .waitForExistence(timeout: 10)
        )

        let backButton = app.navigationBars.buttons.element(boundBy: 0)

        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        backButton.tap()

        XCTAssertTrue(
            app.navigationBars["Gymshark"]
                .waitForExistence(timeout: 10)
        )
    }
    
    /// Verifies that searching for a product that does not exist
    ///
    func test_Search_NoMatch_ShowsNoResults() {
        app = XCUIApplication()
        let searchField = app.searchFields["Search products or colours"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 10))
        searchField.tap()
        searchField.typeText("xyz12345")

        XCTAssertTrue(app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH 'No Results'")
        ).firstMatch.waitForExistence(timeout: 5))
    }
    
    // MARK: - Product Detail

    /// Verifies that product details are displayed correctly
    
    func test_ProductDetail_DisplaysProductInformation() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Speed Leggings")
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))
        product.tap()

        XCTAssertTrue(
            app.staticTexts["Speed Leggings"].waitForExistence(timeout: 10)
        )

        XCTAssertTrue(app.staticTexts["Navy"].exists)
        XCTAssertTrue(app.staticTexts["£10.00"].exists)
        XCTAssertTrue(app.staticTexts["In Stock"].exists)
    }
    
    /// Verifies that the product description is displayed.
        func test_ProductDetail_DisplaysProductDescription() {
            app = XCUIApplication()
            let product = app.buttons.matching(
                NSPredicate(
                    format: "label CONTAINS %@",
                    "Speed Leggings"
                )
            ).firstMatch

            XCTAssertTrue(product.waitForExistence(timeout: 10))
            product.tap()

            XCTAssertTrue(
                app.staticTexts["Product Description"]
                    .waitForExistence(timeout: 10)
            )
        }

    // MARK: - Size Selection

    /// Verifies that available sizes can be selected.
    func test_ProductDetail_SelectsAvailableSize() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Speed Leggings")
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))
        product.tap()

        // Select XS
        let xsButton = app.buttons["XS"]

        XCTAssertTrue(xsButton.waitForExistence(timeout: 10))

        xsButton.tap()

        XCTAssertTrue(
            app.staticTexts["Selected size: XS"].exists
        )

        // Select L
        let sizeButton = app.buttons["L"]

        XCTAssertTrue(sizeButton.waitForExistence(timeout: 10))
        XCTAssertTrue(sizeButton.isEnabled)

        sizeButton.tap()

        XCTAssertTrue(
            app.staticTexts["Selected size: L"]
                .waitForExistence(timeout: 10)
        )
    }

    /* unavailable sizes */
    /// Verifies that unavailable sizes cannot be selected.
    func test_ProductDetail_DisablesUnavailableSize() {
        app = XCUIApplication()
        let product = app.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "Speed Leggings")
        ).firstMatch

        XCTAssertTrue(product.waitForExistence(timeout: 10))
        product.tap()

        let sizeButton = app.buttons["M"]

        XCTAssertTrue(sizeButton.waitForExistence(timeout: 10))
        XCTAssertFalse(sizeButton.isEnabled)
        XCTAssertFalse(app.staticTexts["Selected size: M"].exists)
    }

}
