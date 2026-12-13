//
//  OrganizerView.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import Komponents
import PhotosUI
import SwiftUI

// swiftlint:disable type_body_length
struct OrganizerView: View {
    @Environment(SauceNAO.self) var nao
    @AppStorage(wrappedValue: true, kSLoadsSubfolders) var organizerLoadsSubfolders: Bool
    @AppStorage(wrappedValue: true, kSAPISourceDanbooru) var apiSourceDanbooruEnabled: Bool
    @AppStorage(wrappedValue: true, kSAPISourceGelbooru) var apiSourceGelbooruEnabled: Bool
    @AppStorage(wrappedValue: true, kSAPISourcePixiv) var apiSourcePixivEnabled: Bool
    @AppStorage(wrappedValue: true, kSAPISourceX) var apiSourceXEnabled: Bool
    @AppStorage(wrappedValue: true, kSRenameIncludesMaterial) var organizerRenameIncludesMaterial: Bool
    @AppStorage(wrappedValue: true, kSRenameIncludesCharacter) var organizerRenameIncludesCharacters: Bool
    @AppStorage(wrappedValue: 1, kSDelay) var apiDelay: Int

    @AppStorage(wrappedValue: .medium, kSImageGridSize) var organizerImageGridSize: GridSize

    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    @State var viewPath: [ViewPath] = []
    @State var selectedCollection: OrganizerCollection? = .all
    @State var selectedImage: URL?
    @State var isInspectorPresented: Bool = false
    @State var columnVisibility: NavigationSplitViewVisibility = .all
    @State var containerWidth: CGFloat = .zero
    @State var isSidebarAutoHidden: Bool = false

    @State var isPickingFolder: Bool = false
    @State var isPickingPhotos: Bool = false
    @State var isLoadingFiles: Bool = false
    @State var isSearching: Bool = false
    @State var isOrganizing: Bool = false
    @State var isOrganizingPhotos: Bool = false
    @State var isConfirmingRename: Bool = false
    @State var isRenaming: Bool = false
    @State var isRenameComplete: Bool = false
    @State var isOrganizeComplete: Bool = false
    @State var isConfirmingFolderOrganize: Bool = false
    @State var isOrganizingFolders: Bool = false
    @State var isFolderOrganizeComplete: Bool = false

    @State var progressCompleted: Int = 0
    @State var progressTotal: Int = 0

    @State var renameExamples: String = ""
    @State var renameCount: Int = 0
    @State var organizeCount: Int = 0

    @State var apiKeyInput: String = ""

    @Namespace var namespace

    var isRegularLayout: Bool { horizontalSizeClass == .regular }
    var isBusy: Bool { isSearching || isLoadingFiles || isRenaming || isOrganizingPhotos || isOrganizingFolders }

    var body: some View {
        Group {
            if isRegularLayout {
                splitLayout
            } else {
                compactLayout
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { newValue in
            containerWidth = newValue
        }
        .onChange(of: horizontalSizeClass) { _, newValue in
            adaptSelection(to: newValue)
        }
        .onChange(of: isInspectorPresented) { _, isPresented in
            adaptSidebar(toInspectorPresented: isPresented)
        }
        .sheet(isPresented: $isPickingFolder) {
            FolderPicker(onFolderPicked: loadFolderContents)
        }
        .sheet(isPresented: $isPickingPhotos) {
            PhotosImporter(onPhotosPicked: loadPhotosContents)
        }
        .alert(
            "Alert.ConfirmOrganize",
            isPresented: $isOrganizing
        ) {
            Button("Shared.RenameFiles", action: {})
            Button("Shared.SortIntoFolders", action: {})
            Button("Shared.Cancel", role: .cancel, action: {})
        }
        .alert(
            "Alert.ConfirmRename.\(self.renameExamples)",
            isPresented: $isConfirmingRename
        ) {
            Button("Shared.Start", action: startFileRename)
            Button("Shared.Cancel", role: .cancel, action: {})
        }
        .alert(
            "Alert.RenameComplete.\(self.renameCount)",
            isPresented: $isRenameComplete
        ) {
            Button("Shared.OK", role: .cancel, action: {})
        }
        .alert(
            "Alert.OrganizeComplete.\(self.organizeCount)",
            isPresented: $isOrganizeComplete
        ) {
            Button("Shared.OK", role: .cancel, action: {})
        }
        .confirmationDialog(
            "Alert.ConfirmFolderOrganize",
            isPresented: $isConfirmingFolderOrganize,
            titleVisibility: .visible
        ) {
            Button("Shared.MoveIntoFolders", action: { startFolderOrganize(copying: false) })
            Button("Shared.CopyIntoFolders", action: { startFolderOrganize(copying: true) })
            Button("Shared.Cancel", role: .cancel, action: {})
        }
        .alert(
            "Alert.FolderOrganizeComplete.\(self.organizeCount)",
            isPresented: $isFolderOrganizeComplete
        ) {
            Button("Shared.OK", role: .cancel, action: {})
        }
    }

    func setAPIKey() {
        withAnimation {
            nao.setAPIKey(apiKeyInput)
        } completion: {
            apiKeyInput = ""
        }
    }

    func openAccountView() {
        viewPath.append(.account)
    }

    func openSettingsView() {
        viewPath.append(.more)
    }

    func openPicker() {
        isPickingFolder = true
    }

    func openPhotosPicker() {
        isPickingPhotos = true
    }

    func loadPhotosContents(results: [PHPickerResult]) {
        UIApplication.shared.isIdleTimerDisabled = true
        withAnimation {
            isLoadingFiles = true
        } completion: {
            Task {
                await nao.add(pickerResults: results, progress: updateProgress)
                withAnimation {
                    isLoadingFiles = false
                } completion: {
                    updateProgress(0, 0)
                    UIApplication.shared.isIdleTimerDisabled = false
                }
            }
        }
    }

    func loadFolderContents(url: URL) {
        UIApplication.shared.isIdleTimerDisabled = true
        withAnimation {
            isLoadingFiles = true
        } completion: {
            Task {
                await nao.add(folder: url,
                              includesSubdirectories: organizerLoadsSubfolders,
                              progress: updateProgress)
                withAnimation {
                    isLoadingFiles = false
                } completion: {
                    updateProgress(0, 0)
                    UIApplication.shared.isIdleTimerDisabled = false
                }
            }
        }
    }

    func updateProgress(_ completed: Int, _ total: Int) {
        progressCompleted = completed
        progressTotal = total
    }

    func startImageSearch() {
        UIApplication.shared.isIdleTimerDisabled = true
        let sources: [SauceNAO.Source] = [
            (apiSourceDanbooruEnabled ? .danbooru : nil),
            (apiSourceGelbooruEnabled ? .gelbooru : nil),
            (apiSourcePixivEnabled ? .pixiv : nil),
            (apiSourceXEnabled ? .elonX : nil)
        ].compactMap({ $0 })
        updateProgress(0, nao.queue.count)
        withAnimation {
            isSearching = true
        } completion: {
            Task {
                for await (imageURL, resultType, result) in nao.searchAll(in: sources, delay: apiDelay) {
                    debugPrint(imageURL, resultType, result.debugDescription)
                    updateProgress(progressCompleted + 1, progressTotal)
                }
                withAnimation {
                    isSearching = false
                } completion: {
                    updateProgress(0, 0)
                    UIApplication.shared.isIdleTimerDisabled = false
                }
            }
        }
    }

    func startFileRename() {
        UIApplication.shared.isIdleTimerDisabled = true
        self.renameExamples = ""
        self.renameCount = 0
        withAnimation {
            isRenaming = true
        } completion: {
            Task {
                for await (url, newURL) in nao.renameAll(
                    includeMaterialName: organizerRenameIncludesMaterial,
                    includeCharacterNames: organizerRenameIncludesCharacters
                ) {
                    debugPrint(url.lastPathComponent, newURL.lastPathComponent)
                    self.renameCount += 1
                }
                withAnimation {
                    isRenaming = false
                } completion: {
                    UIApplication.shared.isIdleTimerDisabled = false
                    self.isRenameComplete = true
                }
            }
        }
    }

    func confirmRename() {
        Task {
            var renameExamples: [String] = []
            for await (url, newURL) in nao.renameAll(
                includeMaterialName: organizerRenameIncludesMaterial,
                includeCharacterNames: organizerRenameIncludesCharacters,
                rehearse: true
            ) {
                let example = "\(url.lastPathComponent) → \(newURL.lastPathComponent)"
                if !renameExamples.contains(example) {
                    renameExamples.append(example)
                }
            }
            self.renameExamples = renameExamples.joined(separator: "\n")
            self.isConfirmingRename = true
        }
    }

    func startPhotosOrganize() {
        UIApplication.shared.isIdleTimerDisabled = true
        self.organizeCount = 0
        withAnimation {
            isOrganizingPhotos = true
        } completion: {
            Task {
                let count = await nao.organizeInPhotos()
                self.organizeCount = count
                withAnimation {
                    isOrganizingPhotos = false
                } completion: {
                    UIApplication.shared.isIdleTimerDisabled = false
                    self.isOrganizeComplete = true
                }
            }
        }
    }

    func startFolderOrganize(copying: Bool) {
        UIApplication.shared.isIdleTimerDisabled = true
        self.organizeCount = 0
        withAnimation {
            isOrganizingFolders = true
        } completion: {
            Task {
                for await (url, newURL) in nao.organizeIntoFolders(copying: copying) {
                    if !copying, selectedImage == url {
                        selectedImage = newURL
                    }
                    self.organizeCount += 1
                }
                withAnimation {
                    isOrganizingFolders = false
                } completion: {
                    UIApplication.shared.isIdleTimerDisabled = false
                    self.isFolderOrganizeComplete = true
                }
            }
        }
    }

    func retryFailed() {
        withAnimation { nao.requeueFailed() }
        startImageSearch()
    }

    func removeAllFiles() {
        withAnimation {
            nao.clear()
            selectedImage = nil
            selectedCollection = .all
        }
    }

    func selectImage(_ imageURL: URL) {
        if isRegularLayout {
            withAnimation(.smooth(duration: 0.25)) {
                selectedImage = imageURL
                isInspectorPresented = true
            }
        } else {
            openPreview(imageURL)
        }
    }

    func openPreview(_ imageURL: URL) {
        viewPath.append(.preview(imageURL: imageURL))
    }

    func adaptSidebar(toInspectorPresented isPresented: Bool) {
        let fitsAllColumns = containerWidth >= 1100.0
        withAnimation(.smooth(duration: 0.3)) {
            if isPresented, !fitsAllColumns, columnVisibility != .detailOnly {
                columnVisibility = .detailOnly
                isSidebarAutoHidden = true
            } else if !isPresented, isSidebarAutoHidden {
                columnVisibility = .all
                isSidebarAutoHidden = false
            }
        }
    }

    func adaptSelection(to sizeClass: UserInterfaceSizeClass?) {
        if sizeClass == .regular {
            guard case .preview(let imageURL) = viewPath.last else { return }
            viewPath.removeAll { if case .preview = $0 { true } else { false } }
            selectedImage = imageURL
            isInspectorPresented = true
        } else if isInspectorPresented, let selectedImage {
            viewPath.append(.preview(imageURL: selectedImage))
        }
    }
}
// swiftlint:enable type_body_length
