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

    @State private var attributedText: AttributedString?

    var body: some View {

        Group {

            if let attributedText {
                Text(attributedText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .task(id: html) {

            attributedText = nil

            let convertedText = await Task.detached(
                priority: .userInitiated
            ) {

                let data = Data(html.utf8)

                guard let nsAttributedString = try? NSAttributedString(
                    data: data,
                    options: [
                        .documentType: NSAttributedString.DocumentType.html,
                        .characterEncoding: String.Encoding.utf8.rawValue
                    ],
                    documentAttributes: nil
                ) else {
                    return nil as AttributedString?
                }

                return AttributedString(nsAttributedString)
            }.value

            guard !Task.isCancelled else { return }

            attributedText = convertedText
        }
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
