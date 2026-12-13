//
//  ToroGrid.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import SwiftUI

struct ToroGrid: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    @Binding var imageURLs: [URL]
    var selection: URL?
    var previewAction: ((URL) -> Void)
    var namespace: Namespace.ID
    var category: SauceNAO.Category?

    @State var dropTargetURL: URL?

    @AppStorage(wrappedValue: .medium, kSImageGridSize) var organizerImageGridSize: GridSize

    init(
        _ imageURLs: Binding<[URL]>,
        selection: URL? = nil,
        previewAction: @escaping (URL) -> Void,
        namespace: Namespace.ID,
        category: SauceNAO.Category? = nil
    ) {
        self._imageURLs = imageURLs
        self.selection = selection
        self.previewAction = previewAction
        self.namespace = namespace
        self.category = category
    }

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: minimumCellSize), spacing: cellSpacing)],
            spacing: cellSpacing
        ) {
            ForEach(imageURLs, id: \.self) { imageURL in
                Button {
                    previewAction(imageURL)
                } label: {
                    ToroImage(imageURL: imageURL)
                        .overlay {
                            if selection == imageURL {
                                Rectangle()
                                    .strokeBorder(.tint, lineWidth: 3.0)
                                    .overlay(alignment: .bottomTrailing) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.body.weight(.semibold))
                                            .symbolRenderingMode(.palette)
                                            .foregroundStyle(.white, .tint)
                                            .padding(6.0)
                                    }
                                    .transition(.opacity)
                            }
                        }
                        .matchedGeometryEffect(id: imageURL.absoluteString, in: namespace)
                        .matchedTransitionSource(id: imageURL.absoluteString, in: namespace)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(imageURL.lastPathComponent))
                .accessibilityAddTraits(selection == imageURL ? .isSelected : [])
                .modifier(MovableGridItem(imageURL: imageURL, category: category,
                                          dropTargetURL: $dropTargetURL))
            }
        }
        .animation(.smooth(duration: 0.2), value: selection)
    }

    var minimumCellSize: CGFloat {
        let scale: CGFloat = horizontalSizeClass == .regular ? 1.25 : 1.0
        switch organizerImageGridSize {
        case .small: return 40.0 * scale
        case .medium: return 80.0 * scale
        case .large: return 110.0 * scale
        }
    }

    var cellSpacing: CGFloat {
        organizerImageGridSize == .small ? 1.0 : 2.0
    }
}

private struct MovableGridItem: ViewModifier {
    @Environment(SauceNAO.self) var nao
    var imageURL: URL
    var category: SauceNAO.Category?
    @Binding var dropTargetURL: URL?

    func body(content: Content) -> some View {
        if let category {
            content
                .overlay {
                    if dropTargetURL == imageURL {
                        Rectangle()
                            .strokeBorder(.tint, lineWidth: 3.0)
                            .allowsHitTesting(false)
                    }
                }
                .draggable(imageURL.absoluteString) {
                    ToroImage(imageURL: imageURL)
                        .frame(width: 80.0, height: 80.0)
                        .environment(nao)
                }
                .dropDestination(for: String.self) { items, _ in
                    let urls = items.compactMap(URL.init(string:))
                    for url in urls {
                        nao.move(url, to: category, before: imageURL)
                    }
                    return !urls.isEmpty
                } isTargeted: { isTargeted in
                    if isTargeted {
                        dropTargetURL = imageURL
                    } else if dropTargetURL == imageURL {
                        dropTargetURL = nil
                    }
                }
                .contextMenu {
                    let otherCategories = nao.categories.filter { $0 != category }
                    if !otherCategories.isEmpty {
                        Menu("Shared.MoveToCategory", systemImage: "folder") {
                            ForEach(otherCategories, id: \.self) { otherCategory in
                                Button(otherCategory.albumName()) {
                                    nao.move(imageURL, to: otherCategory)
                                }
                            }
                        }
                    }
                }
        } else {
            content
        }
    }
}
