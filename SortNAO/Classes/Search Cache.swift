//
//  Search Cache.swift
//  SortNAO
//

import CryptoKit
import Foundation

actor SearchCache {
    static let shared = SearchCache()

    static let expiry: TimeInterval = 7 * 24 * 60 * 60

    private let directory: URL

    init() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        directory = caches.appendingPathComponent("SauceNAO", isDirectory: true)
    }

    nonisolated static func key(for imageData: Data, parameters: [String]) -> String {
        var hasher = SHA256()
        hasher.update(data: imageData)
        for parameter in parameters {
            hasher.update(data: Data(parameter.utf8))
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    func data(for key: String) -> Data? {
        let fileURL = fileURL(for: key)
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
              let modified = attributes[.modificationDate] as? Date else {
            return nil
        }
        if Date().timeIntervalSince(modified) > Self.expiry {
            try? FileManager.default.removeItem(at: fileURL)
            return nil
        }
        return try? Data(contentsOf: fileURL)
    }

    func store(_ data: Data, for key: String) {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? data.write(to: fileURL(for: key), options: .atomic)
    }

    func removeExpired() {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return }
        let now = Date()
        for file in files {
            let modified = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate ?? .distantPast
            if now.timeIntervalSince(modified) > Self.expiry {
                try? FileManager.default.removeItem(at: file)
            }
        }
    }

    func clear() {
        try? FileManager.default.removeItem(at: directory)
    }

    private func fileURL(for key: String) -> URL {
        directory.appendingPathComponent(key).appendingPathExtension("json")
    }
}
