//
//  HTMLDescriptionView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//


import SwiftUI

struct HTMLDescriptionView: View {

    let html: String

    @State private var attributedText: AttributedString?

    var body: some View {
        Group {
            if let attributedText {
                Text(attributedText)
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task(id: html) {
            attributedText = HTMLConverter.attributedString(from: html)
        }
    }
}

@MainActor
enum HTMLConverter {

    static func attributedString(from html: String) -> AttributedString {

        guard let mutable = try? NSMutableAttributedString(
            data: Data(html.utf8),
            options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ],
            documentAttributes: nil
        ) else {
            return AttributedString(html)   // fallback: show raw text
        }

        let fullRange = NSRange(location: 0, length: mutable.length)

        // Let the system pick the text colour (works in dark mode)
        mutable.removeAttribute(.foregroundColor, range: fullRange)

        // Replace Times New Roman with the body font, keeping bold/italic
        mutable.enumerateAttribute(.font, in: fullRange) { value, range, _ in
            guard let font = value as? UIFont else { return }
            let traits = font.fontDescriptor.symbolicTraits
                .intersection([.traitBold, .traitItalic])
            let base = UIFont.preferredFont(forTextStyle: .body)
            let descriptor = base.fontDescriptor.withSymbolicTraits(traits)
                ?? base.fontDescriptor
            mutable.addAttribute(
                .font,
                value: UIFont(descriptor: descriptor, size: 0),
                range: range
            )
        }

        return (try? AttributedString(mutable, including: \.uiKit))
            ?? AttributedString(mutable.string)
    }
}
