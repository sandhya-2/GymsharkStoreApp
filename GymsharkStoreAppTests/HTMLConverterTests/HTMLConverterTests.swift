//
//  HTMLConverterTests.swift
//  GymsharkStoreAppTests
//
//  Created by Sandhya on 09/12/2026.
//

import XCTest
@testable import GymsharkStoreApp

@MainActor
final class HTMLConverterTests: XCTestCase {

    private func plainText(from html: String) -> String {
        String(HTMLConverter.attributedString(from: html).characters)
    }

    func test_Convert_RemovesHTMLTags() {
        let text = plainText(from: "<p>Hello <strong>world</strong></p>")

        XCTAssertTrue(text.contains("Hello world"))
        XCTAssertFalse(text.contains("<p>"))
        XCTAssertFalse(text.contains("<strong>"))
    }

    func test_Convert_PreservesListItemText() {
        let text = plainText(from: "<ul><li>Lightweight</li><li>Four-way stretch</li></ul>")

        XCTAssertTrue(text.contains("Lightweight"))
        XCTAssertTrue(text.contains("Four-way stretch"))
    }

    func test_Convert_HandlesLineBreaks() {
        let text = plainText(from: "- Full length legging<br>- High-waisted")

        XCTAssertTrue(text.contains("Full length legging"))
        XCTAssertTrue(text.contains("High-waisted"))
        XCTAssertFalse(text.contains("<br"))
    }

    func test_Convert_IgnoresStrayMetaAndDivTags() {
        let text = plainText(
            from: "<meta charset=\"utf-8\"><div class=\"x\"><p>Description</p></div>"
        )

        XCTAssertTrue(text.contains("Description"))
        XCTAssertFalse(text.contains("<meta"))
        XCTAssertFalse(text.contains("<div"))
    }

    func test_Convert_WithEmptyString_ReturnsEmptyText() {
        XCTAssertTrue(plainText(from: "").isEmpty)
    }

    func test_Convert_WithPlainText_ReturnsSameText() {
        XCTAssertTrue(plainText(from: "Just text").contains("Just text"))
    }

    func test_Convert_WithRealProductDescription_Succeeds() throws {
        let product = try XCTUnwrap(TestData.products().first)

        let text = plainText(from: product.description)

        XCTAssertFalse(text.isEmpty)
        XCTAssertFalse(text.contains("<br"))
        XCTAssertFalse(text.contains("data-mce-fragment"))
    }
}
