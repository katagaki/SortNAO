//
//  ToroThumbActivityIndicator.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/16.
//

import SwiftUI

struct ToroThumbActivityIndicator: View {
    @ScaledMetric(relativeTo: .title2) var diameter: CGFloat = 60.0

    var body: some View {
        ProgressView()
            .controlSize(.large)
            .frame(width: diameter, height: diameter)
            .toroGlass(in: .circle)
    }
}
