//
//  HTMLDescriptionView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI
import Foundation

struct HTMLDescriptionView: View {

    let html: String

    private var attributedText: AttributedString {
        do {
            let data = Data(html.utf8)

            let nsAttributedString = try NSAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
            )

            return AttributedString(nsAttributedString)

        } catch {
            return AttributedString(
                html.replacingOccurrences(
                    of: "<[^>]+>",
                    with: "",
                    options: .regularExpression
                )
            )
        }
    }

    var body: some View {
        Text(attributedText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HTMLDescriptionView(
        html: """
        <h2>Product Description</h2>
        <p>Designed for performance and comfort.</p>
        <ul>
            <li>Lightweight fabric</li>
            <li>Sweat-wicking technology</li>
            <li>Four-way stretch</li>
        </ul>
        <p><strong>Perfect for:</strong> Training and everyday wear.</p>
        """
    )
    .padding()
}
