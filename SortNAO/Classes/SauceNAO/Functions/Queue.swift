//
//  Queue.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/20.
//

import Foundation
import SwiftUI
import UIKit

extension SauceNAO {
    private func supports(_ fileURL: URL) -> Bool {
        let attributes = try? fileURL.resourceValues(forKeys: [.isRegularFileKey])
        if attributes?.isRegularFile ?? false {
            let fileExtension = fileURL.pathExtension.lowercased()
            return self.supportedExtensions.contains(fileExtension)
        } else {
            return false
        }
    }

    @MainActor
    public func add(
        folder folderURL: URL,
        includesSubdirectories: Bool = true,
        progress: (@MainActor (Int, Int) -> Void)? = nil
    ) async {
        if folderURL.startAccessingSecurityScopedResource() {
            let options: FileManager.DirectoryEnumerationOptions = (
                includesSubdirectories ?
                [.skipsHiddenFiles] :
                    [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
            )
            guard let enumerator = FileManager.default.enumerator(
                at: folderURL,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: options
            ) else {
                return
            }
            let fileURLs = AnySequence(enumerator).compactMap { $0 as? URL }.filter { self.supports($0) }
            progress?(0, fileURLs.count)
            for (index, fileURL) in fileURLs.enumerated() {
                await self.add(file: fileURL)
                if self.queue.contains(fileURL) {
                    self.urlToRootFolder[fileURL] = folderURL
                }
                progress?(index + 1, fileURLs.count)
            }
        }
    }

    @MainActor
    public func add(file imageURL: URL) async {
        if self.supports(imageURL) {
            if !self.thumbnails.keys.contains(imageURL) {
                self.thumbnails[imageURL] = await self.thumbnail(imageURL)
            }
            if !self.queue.contains(imageURL) {
                withAnimation {
                    self.queue.append(imageURL)
                }
            }
        }
    }

    public func remove(_ imageURL: URL) {
        withAnimation {
            self.queue.removeAll(where: { $0 == imageURL })
        }
        self.thumbnails.removeValue(forKey: imageURL)
        self.urlToRootFolder.removeValue(forKey: imageURL)
    }

    public func requeueFailed() {
        withAnimation {
            for failedImageURL in self.failed where !self.queue.contains(failedImageURL) {
                self.queue.append(failedImageURL)
            }
            self.failed.removeAll()
        }
    }

    public func clear() {
        withAnimation {
            self.queue.removeAll()
            self.failed.removeAll()
            self.succeeded.removeAll()
            self.categorized.removeAll()
            self.noMatches.removeAll()
            self.thumbnails.removeAll()
            self.photosImportedURLs.removeAll()
            self.photoAssetIdentifiers.removeAll()
            self.urlToAssetIdentifier.removeAll()
            self.urlToRootFolder.removeAll()
        }
    }
}
