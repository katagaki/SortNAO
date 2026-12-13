//
//  ImageInspector.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

struct ImageInspector: View {
    var imageURL: URL?
    var expandAction: (URL) -> Void
    var retryAction: (() -> Void)?

    var body: some View {
        Group {
            if let imageURL {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16.0) {
                        Button {
                            expandAction(imageURL)
                        } label: {
                            FullImage(imageURL: imageURL)
                                .frame(maxWidth: .infinity, maxHeight: 360.0)
                                .clipShape(.rect(cornerRadius: 18.0, style: .continuous))
                                .overlay(alignment: .bottomTrailing) {
                                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                                        .font(.footnote.weight(.semibold))
                                        .padding(8.0)
                                        .toroGlass(in: .circle)
                                        .padding(8.0)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Shared.ViewFullImage"))
                        Text(imageURL.lastPathComponent)
                            .font(.headline)
                            .lineLimit(2)
                            .textSelection(.enabled)
                        SauceResultsView(imageURL: imageURL, retryAction: retryAction)
                    }
                    .padding(16.0)
                }
                .id(imageURL)
                .transition(.opacity)
            } else {
                ContentUnavailableView(
                    "Detail.NoSelection.Title",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Detail.NoSelection.Description")
                )
            }
        }
        .animation(.smooth(duration: 0.2), value: imageURL)
    }
}
