//
//  SourceIcon.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

struct SourceIcon: View {
    var source: SauceNAO.Source?
    var size: CGFloat = 24.0

    var body: some View {
        Group {
            switch source {
            case .danbooru: Image(.sourceDanbooru).resizable()
            case .gelbooru: Image(.sourceGelbooru).resizable()
            case .pixiv, .pixivHistorical: Image(.sourcePixiv).resizable()
            case .elonX: Image(.sourceElonX).resizable()
            default:
                Image(systemName: "globe")
                    .font(.system(size: size * 0.6))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.fill.tertiary)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: size / 4.0, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: size / 4.0, style: .continuous)
                .stroke(.primary.tertiary, lineWidth: 1 / 3)
        }
        .accessibilityHidden(true)
    }
}
