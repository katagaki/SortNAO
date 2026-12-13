//
//  OrganizerCollection.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import Foundation

enum OrganizerCollection: Hashable {
    case all
    case queued
    case noMatches
    case failed
    case category(SauceNAO.Category)

    func includes(_ other: OrganizerCollection) -> Bool {
        self == .all || self == other
    }
}
