//
//  OrganizerView+Content.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

extension OrganizerView {
    var isLibraryEmpty: Bool {
        nao.queue.isEmpty && nao.categorized.isEmpty && nao.noMatches.isEmpty && nao.failed.isEmpty
    }

    var gridSelection: URL? {
        isRegularLayout && isInspectorPresented ? selectedImage : nil
    }

    func organizerList(for collection: OrganizerCollection) -> some View {
        ToroList {
            if collection == .all {
                if isLibraryEmpty {
                    if nao.isAPIKeySet {
                        EmptyLibraryView()
                            .containerRelativeFrame(.vertical, alignment: .center) { length, _ in length * 0.7 }
                    } else {
                        EmptyLibraryView()
                            .padding(.vertical, 24.0)
                    }
                }
                if !nao.isAPIKeySet {
                    apiKeyCard
                }
            }
            organizerSections(for: collection)
        }
        #if !targetEnvironment(macCatalyst)
        .background(
            .linearGradient(
                colors: [.backgroundGradientTop, .backgroundGradientBottom],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        #endif
    }

    @ViewBuilder
    func organizerSections(for collection: OrganizerCollection) -> some View {
        if collection.includes(.queued), !nao.queue.isEmpty {
            ToroSection(title: "Card.Queued.Title",
                        footer: "Card.Queued.Footer.\(Image(systemName: "sparkle.magnifyingglass"))",
                        contentInsets: .init()) {
                ToroGrid(Bindable(nao).queue, selection: gridSelection,
                         previewAction: selectImage, namespace: namespace)
            } header: {
                countBadge(nao.queue.count)
            }
        }
        ForEach(nao.categories.filter { collection.includes(.category($0)) }, id: \.self) { category in
            ToroSection(titleAttributed: category.displayName(),
                        contentInsets: .init()) {
                ToroGrid(.constant(nao.urls(in: category)), selection: gridSelection,
                         previewAction: selectImage, namespace: namespace, category: category)
            } header: {
                SourceIcon(source: category.source)
            }
        }
        if collection.includes(.noMatches), !nao.noMatches.isEmpty {
            ToroSection(title: "Card.NoMatches.Title",
                        footer: "Card.NoMatches.Description",
                        contentInsets: .init()) {
                ToroGrid(.constant(nao.noMatchesURLs), selection: gridSelection,
                         previewAction: selectImage, namespace: namespace)
            } header: {
                countBadge(nao.noMatches.count)
            }
        }
        if collection.includes(.failed), !nao.failed.isEmpty {
            ToroSection(title: "Card.Failed.Title",
                        footer: "Card.Failed.Description",
                        contentInsets: .init()) {
                ToroGrid(Bindable(nao).failed, selection: gridSelection,
                         previewAction: selectImage, namespace: namespace)
            } header: {
                Button("Shared.Retry", systemImage: "arrow.clockwise", action: retryFailed)
                    .disabled(isBusy)
            }
        }
    }

    func countBadge(_ count: Int) -> some View {
        Text(count, format: .number)
            .font(.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8.0)
            .padding(.vertical, 2.0)
            .background(.fill.tertiary, in: .capsule)
    }

    var apiKeyCard: some View {
        ToroSection(title: "Card.APIKey.Title",
                    footer: "Card.APIKey.Description.\(Image(systemName: "person.crop.circle"))") {
            Text("Card.APIKey.Input.Title")
            SecureField("Card.APIKey.Input.Placeholder", text: $apiKeyInput)
                .textFieldStyle(.roundedBorder)
            Button(action: setAPIKey) {
                Label("Shared.Save", systemImage: "key.fill")
                    .frame(maxWidth: .infinity)
            }
            .toroGlassButtonStyle(prominent: true)
            .controlSize(.large)
            .disabled(apiKeyInput.trimmingCharacters(in: .whitespaces) == "")
        }
        .frame(maxWidth: 560.0)
        .frame(maxWidth: .infinity)
    }

    var activityLabel: LocalizedStringKey {
        if isLoadingFiles {
            "Progress.LoadingFiles"
        } else if isSearching {
            "Progress.Searching"
        } else {
            "Progress.Working"
        }
    }

    @ViewBuilder
    var actionBarButtons: some View {
        if isBusy {
            ToroThumbActivityIndicator(label: activityLabel,
                                       completed: progressCompleted,
                                       total: progressTotal)
        } else {
            if nao.queue.isEmpty {
                ToroThumbButton(imageName: "folder.badge.plus",
                                label: isLibraryEmpty ? "Shared.AddFolder" : nil,
                                action: openPicker)
                    .accessibilityLabel(Text("Shared.AddFolder"))
                ToroThumbButton(imageName: "photo.badge.plus",
                                label: isLibraryEmpty ? "Shared.AddPhotos" : nil,
                                action: openPhotosPicker)
                    .accessibilityLabel(Text("Shared.AddPhotos"))
            }
            if nao.isReady {
                ToroThumbButton(imageName: "sparkle.magnifyingglass",
                                accentColor: .send,
                                action: startImageSearch)
                    .accessibilityLabel(Text("Shared.Images.Search"))
            }
            if !nao.categories.isEmpty {
                if nao.hasPhotosImports {
                    ToroThumbButton(imageName: "photo.stack.fill",
                                    accentColor: .confirm,
                                    action: startPhotosOrganize)
                        .accessibilityLabel(Text("Shared.Images.OrganizePhotos"))
                } else {
                    ToroThumbButton(imageName: "sparkles.rectangle.stack.fill",
                                    accentColor: .confirm,
                                    action: confirmRename)
                        .accessibilityLabel(Text("Shared.Images.Organize"))
                    if nao.hasFolderImports {
                        ToroThumbButton(imageName: "folder.fill",
                                        accentColor: .confirm,
                                        action: { isConfirmingFolderOrganize = true })
                            .accessibilityLabel(Text("Shared.SortIntoFolders"))
                    }
                }
            }
            if !nao.queue.isEmpty || !nao.categorized.isEmpty {
                ToroThumbButton(imageName: "trash.fill", accentColor: .red, action: removeAllFiles)
                    .accessibilityLabel(Text("Shared.Images.RemoveAll"))
            }
        }
    }

    @ToolbarContentBuilder
    var commonToolbar: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarTrailing) {
                gridSizeMenu
            }
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Shared.Account", systemImage: "person.crop.circle", action: openAccountView)
                Button("Shared.More", systemImage: "ellipsis", action: openSettingsView)
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) {
                HStack {
                    gridSizeMenu
                    ToroToolbarButton(iconName: "person.fill", action: openAccountView)
                        .accessibilityLabel(Text("Shared.Account"))
                    ToroToolbarButton(iconName: "ellipsis", action: openSettingsView)
                        .accessibilityLabel(Text("Shared.More"))
                }
            }
        }
    }

    var gridSizeMenu: some View {
        Menu("GridSize.Title", systemImage: gridSizeSymbol) {
            Picker("GridSize.Title", selection: $organizerImageGridSize) {
                Label("GridSize.Small", systemImage: "square.grid.4x3.fill")
                    .tag(GridSize.small)
                Label("GridSize.Medium", systemImage: "square.grid.3x3")
                    .tag(GridSize.medium)
                Label("GridSize.Large", systemImage: "square.grid.2x2")
                    .tag(GridSize.large)
            }
        }
    }

    var gridSizeSymbol: String {
        switch organizerImageGridSize {
        case .small: "square.grid.4x3.fill"
        case .medium: "square.grid.3x3"
        case .large: "square.grid.2x2"
        }
    }
}
