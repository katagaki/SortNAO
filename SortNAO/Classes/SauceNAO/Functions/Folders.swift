//
//  Folders.swift
//  SortNAO
//
//  Created by Claude on 2026/12/13.
//

import Foundation

extension SauceNAO {
    @MainActor
    public func organizeIntoFolders(copying: Bool = false) -> AsyncStream<(URL, URL)> {
        AsyncStream { continuation in
            let rootFolders = Set(self.urlToRootFolder.values)
            let accessedFolders = rootFolders.filter { $0.startAccessingSecurityScopedResource() }
            defer {
                accessedFolders.forEach { $0.stopAccessingSecurityScopedResource() }
            }

            for (category, urls) in self.categorized {
                let folderName = category.folderName()
                guard !folderName.isEmpty else { continue }
                for url in urls {
                    guard let rootFolder = self.urlToRootFolder[url] else { continue }
                    let destinationFolder = rootFolder.appendingPathComponent(folderName, isDirectory: true)
                    guard url.deletingLastPathComponent().standardizedFileURL.path
                            != destinationFolder.standardizedFileURL.path else { continue }
                    do {
                        try fileManager.createDirectory(at: destinationFolder, withIntermediateDirectories: true)
                        let newURL = uniqueURL(for: url.lastPathComponent, in: destinationFolder)
                        if copying {
                            try fileManager.copyItem(at: url, to: newURL)
                        } else {
                            try fileManager.moveItem(at: url, to: newURL)
                            replaceURL(url, with: newURL, rootFolder: rootFolder)
                        }
                        continuation.yield((url, newURL))
                    } catch {
                        debugPrint(error.localizedDescription)
                    }
                }
            }
            continuation.finish()
        }
    }

    private func uniqueURL(for fileName: String, in folder: URL) -> URL {
        let baseName = (fileName as NSString).deletingPathExtension
        let fileExtension = (fileName as NSString).pathExtension
        var candidate = folder.appendingPathComponent(fileName)
        var index = 2
        while fileManager.fileExists(atPath: candidate.path) {
            let numberedName = fileExtension.isEmpty ?
                "\(baseName) \(index)" : "\(baseName) \(index).\(fileExtension)"
            candidate = folder.appendingPathComponent(numberedName)
            index += 1
        }
        return candidate
    }

    private func replaceURL(_ url: URL, with newURL: URL, rootFolder: URL) {
        if let result = self.succeeded.removeValue(forKey: url) {
            self.succeeded[newURL] = result
        }
        for (category, urls) in self.categorized where urls.contains(url) {
            self.categorized[category] = urls.map { $0 == url ? newURL : $0 }
        }
        if let thumbnail = self.thumbnails.removeValue(forKey: url) {
            self.thumbnails[newURL] = thumbnail
        }
        self.urlToRootFolder.removeValue(forKey: url)
        self.urlToRootFolder[newURL] = rootFolder
    }
}
