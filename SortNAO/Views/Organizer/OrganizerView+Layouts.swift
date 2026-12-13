//
//  OrganizerView+Layouts.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

extension OrganizerView {
    var compactLayout: some View {
        NavigationStack(path: $viewPath) {
            organizerList(for: .all)
                .bottomAccessoryBar { actionBarButtons }
                .navigationTitle("SortNAO")
                .navigationEnabled(namespace: namespace, retryAction: retryFailed)
                .toolbar { commonToolbar }
        }
    }

    var splitLayout: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebar
        } detail: {
            NavigationStack(path: $viewPath) {
                organizerList(for: resolvedCollection)
                    .bottomAccessoryBar { actionBarButtons }
                    .navigationTitle(collectionTitle(resolvedCollection))
                    .navigationBarTitleDisplayMode(.inline)
                    .navigationEnabled(namespace: namespace, retryAction: retryFailed)
                    .toolbar {
                        commonToolbar
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Shared.Details", systemImage: "sidebar.trailing") {
                                withAnimation { isInspectorPresented.toggle() }
                            }
                        }
                    }
            }
            .inspector(isPresented: $isInspectorPresented) {
                ImageInspector(imageURL: selectedImage, expandAction: openPreview, retryAction: retryFailed)
                    .inspectorColumnWidth(min: 300.0, ideal: 360.0, max: 480.0)
            }
        }
        .onChange(of: selectedCollection) {
            viewPath.removeAll()
        }
        .onChange(of: isCollectionAvailable(resolvedCollection)) { _, isAvailable in
            if !isAvailable {
                selectedCollection = .all
            }
        }
    }

    var sidebar: some View {
        List(selection: $selectedCollection) {
            Section("Sidebar.Library") {
                sidebarRow(.all, title: "Sidebar.AllImages",
                           systemImage: "photo.on.rectangle.angled", count: totalImageCount)
                if !nao.queue.isEmpty {
                    sidebarRow(.queued, title: "Card.Queued.Title",
                               systemImage: "tray.full", count: nao.queue.count)
                }
                if !nao.noMatches.isEmpty {
                    sidebarRow(.noMatches, title: "Card.NoMatches.Title",
                               systemImage: "questionmark.square.dashed", count: nao.noMatches.count)
                }
                if !nao.failed.isEmpty {
                    sidebarRow(.failed, title: "Card.Failed.Title",
                               systemImage: "exclamationmark.triangle", count: nao.failed.count)
                }
            }
            if !nao.categories.isEmpty {
                Section("Sidebar.Categories") {
                    ForEach(nao.categories, id: \.self) { category in
                        Label {
                            Text(category.albumName())
                                .lineLimit(2)
                        } icon: {
                            SourceIcon(source: category.source, size: 22.0)
                        }
                        .badge(nao.urls(in: category).count)
                        .tag(OrganizerCollection.category(category))
                        .dropDestination(for: String.self) { items, _ in
                            let urls = items.compactMap(URL.init(string:))
                            for url in urls {
                                nao.move(url, to: category)
                            }
                            return !urls.isEmpty
                        }
                    }
                }
            }
        }
        .animation(.smooth, value: nao.categories.count)
        .navigationTitle("SortNAO")
    }

    func sidebarRow(
        _ collection: OrganizerCollection,
        title: LocalizedStringKey,
        systemImage: String,
        count: Int
    ) -> some View {
        Label(title, systemImage: systemImage)
            .badge(count)
            .tag(collection)
    }

    var resolvedCollection: OrganizerCollection {
        selectedCollection ?? .all
    }

    var totalImageCount: Int {
        nao.queue.count + nao.categorized.values.reduce(0) { $0 + $1.count } +
        nao.noMatches.count + nao.failed.count
    }

    func isCollectionAvailable(_ collection: OrganizerCollection) -> Bool {
        switch collection {
        case .all: true
        case .queued: !nao.queue.isEmpty
        case .noMatches: !nao.noMatches.isEmpty
        case .failed: !nao.failed.isEmpty
        case .category(let category): nao.categorized[category] != nil
        }
    }

    func collectionTitle(_ collection: OrganizerCollection) -> Text {
        switch collection {
        case .all: Text("SortNAO")
        case .queued: Text("Card.Queued.Title")
        case .noMatches: Text("Card.NoMatches.Title")
        case .failed: Text("Card.Failed.Title")
        case .category(let category): Text(category.albumName())
        }
    }
}
