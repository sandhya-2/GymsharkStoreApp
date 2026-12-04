//
//  ProductLabelView.swift
//  GymsharkStoreApp
//
//  Created by Sandhya on 04/12/2026.
//

import SwiftUI

struct ProductLabelView: View {

    let label: String

    var body: some View {
        Text(label)
            .font(.caption2.weight(.semibold))
            .textCase(.uppercase)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.black)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}


//#Preview {
//    ProductLabelView()
//}
