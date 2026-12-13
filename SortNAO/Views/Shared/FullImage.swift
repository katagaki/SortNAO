//
//  FullImage.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

struct FullImage: View {
    var imageURL: URL
    @State var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .transition(.opacity)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 200.0)
            }
        }
        .task(id: imageURL) {
            image = nil
            let url = imageURL
            let loaded = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let data = try? Data(contentsOf: url) else { return nil }
                return UIImage(data: data)?.preparingForDisplay()
            }.value
            withAnimation(.smooth(duration: 0.2)) {
                image = loaded
            }
        }
    }
}
