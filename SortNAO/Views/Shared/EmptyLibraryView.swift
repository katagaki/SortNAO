//
//  EmptyLibraryView.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

struct EmptyLibraryView: View {
    var body: some View {
        VStack(spacing: 16.0) {
            Image(.appIconGlyph)
                .resizable()
                .scaledToFit()
                .padding(10.0)
                .frame(width: 104.0, height: 104.0)
                .toroGlass(in: .rect(cornerRadius: 32.0, style: .continuous))
            VStack(spacing: 6.0) {
                Text("Card.Welcome.Title")
                    .font(.title2.weight(.bold))
                Text("Card.Welcome.Description")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 360.0)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16.0)
    }
}
