//
//  Categories.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/20.
//

import Foundation
import SwiftUI

extension SauceNAO {
    func urls(in category: Category) -> [URL] {
        self.categorized[category] ?? []
    }

    func category(of imageURL: URL) -> Category? {
        self.categorized.first(where: { $0.value.contains(imageURL) })?.key
    }

    func categorize(_ imageURL: URL, result: Response.Result) {
        if let category = try? Category(result: result) {
            self.categorized[category, default: []].append(imageURL)
        }
    }

    func move(_ imageURL: URL, to category: Category, before targetURL: URL? = nil) {
        guard imageURL != targetURL,
              let currentCategory = self.category(of: imageURL),
              self.categorized[category] != nil else { return }
        withAnimation(.smooth) {
            var sourceURLs = self.urls(in: currentCategory)
            let sourceIndex = sourceURLs.firstIndex(of: imageURL)
            sourceURLs.removeAll(where: { $0 == imageURL })
            if currentCategory != category {
                self.categorized[currentCategory] = sourceURLs.isEmpty ? nil : sourceURLs
            }
            var destinationURLs = currentCategory == category ? sourceURLs : self.urls(in: category)
            if let targetURL, let targetIndex = destinationURLs.firstIndex(of: targetURL) {
                let isMovingForward = currentCategory == category && (sourceIndex ?? 0) <= targetIndex
                destinationURLs.insert(imageURL, at: isMovingForward ? targetIndex + 1 : targetIndex)
            } else {
                destinationURLs.append(imageURL)
            }
            self.categorized[category] = destinationURLs
        }
    }
}
