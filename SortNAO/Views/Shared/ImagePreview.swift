//
//  ImagePreview.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import SwiftUI

struct ImagePreview: View {
    var imageURL: URL
    var namespace: Namespace.ID
    var retryAction: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(spacing: 20.0) {
                FullImage(imageURL: imageURL)
                    .containerRelativeFrame(.vertical) { length, _ in length * 0.62 }
                    .frame(maxWidth: .infinity)
                SauceResultsView(imageURL: imageURL, retryAction: retryAction)
                    .padding(.horizontal, 16.0)
            }
            .padding(.bottom, 20.0)
        }
        .scrollIndicators(.never)
        .navigationTitle(imageURL.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTransition(.zoom(sourceID: imageURL.absoluteString, in: namespace))
    }
}
