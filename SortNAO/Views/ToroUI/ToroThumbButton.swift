//
//  ToroThumbButton.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import SwiftUI

struct ToroThumbButton: View {
    var imageName: String
    var accentColor: Color?
    var label: LocalizedStringKey?
    var action: (() -> Void)

    @ScaledMetric(relativeTo: .title2) var diameter: CGFloat = 60.0

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6.0) {
                Image(systemName: imageName)
                    .font(.title2.weight(.semibold))
                    .symbolRenderingMode(.monochrome)
                    .foregroundStyle(.white)
                    .frame(width: diameter, height: diameter)
                    .toroGlass(in: .circle, tint: accentColor ?? .accent, interactive: true)
                if let label {
                    Text(label)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
