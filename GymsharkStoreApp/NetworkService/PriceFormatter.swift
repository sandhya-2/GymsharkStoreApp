//
//  PriceFormatter.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import Foundation

struct PriceFormatter {

    static func format(_ price: Double) -> String {
        let amount = Decimal(price) / 100

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "GBP"
        formatter.locale = Locale(identifier: "en_GB")
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        return formatter.string(
            from: amount as NSDecimalNumber
        ) ?? "£0.00"
    }
}
