//
//  SauceResultsView.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2026/12/13.
//

import SwiftUI

struct SauceResultsView: View {
    @Environment(SauceNAO.self) var nao

    var imageURL: URL
    var retryAction: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 16.0) {
            if let result = nao.succeeded[imageURL] {
                section("Detail.BestMatch") {
                    SauceResultCard(result: result, isBestMatch: true)
                }
            } else if let response = nao.noMatches[imageURL] {
                statusCard(systemImage: "questionmark.square.dashed",
                           title: "Card.NoMatches.Title",
                           description: "Card.NoMatches.Description")
                if !response.results.isEmpty {
                    section("Detail.OtherResults") {
                        ForEach(Array(response.results.enumerated()), id: \.offset) { _, result in
                            SauceResultCard(result: result, isBestMatch: false)
                        }
                    }
                }
            } else if nao.failed.contains(imageURL) {
                statusCard(systemImage: "exclamationmark.triangle",
                           title: "Card.Failed.Title",
                           description: "Card.Failed.Description")
                if let retryAction {
                    Button("Shared.Retry", systemImage: "arrow.clockwise", action: retryAction)
                        .toroGlassButtonStyle()
                        .frame(maxWidth: .infinity)
                }
            } else {
                statusCard(systemImage: "sparkle.magnifyingglass",
                           title: "Detail.Queued.Title",
                           description: "Detail.Queued.Description")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.smooth, value: nao.succeeded[imageURL] != nil)
    }

    func section<Content: View>(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8.0) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4.0)
            content()
        }
    }

    func statusCard(systemImage: String, title: LocalizedStringKey, description: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12.0) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 32.0)
            VStack(alignment: .leading, spacing: 4.0) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0.0)
        }
        .padding(16.0)
        .background(.fill.quinary, in: .rect(cornerRadius: 18.0, style: .continuous))
    }
}

struct SauceResultCard: View {
    var result: SauceNAO.Response.Result
    var isBestMatch: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12.0) {
            HStack(spacing: 12.0) {
                AsyncImage(url: URL(string: result.header.thumbnail)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.clear.background(.fill.tertiary)
                }
                .frame(width: isBestMatch ? 64.0 : 44.0, height: isBestMatch ? 64.0 : 44.0)
                .clipShape(.rect(cornerRadius: 10.0, style: .continuous))
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4.0) {
                    HStack(spacing: 6.0) {
                        SourceIcon(source: SauceNAO.Source(rawValue: result.header.indexId), size: 18.0)
                        Text(sourceName)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                    }
                    similarityBadge
                }
                Spacer(minLength: 0.0)
            }
            if isBestMatch {
                VStack(alignment: .leading, spacing: 8.0) {
                    field("Detail.Title", value: result.data.title)
                    field("Action.Material", value: result.data.material)
                    field("Action.Characters", value: result.data.characters)
                    field("Action.Creator", value: result.data.creator)
                    field("Action.Artist", value: artistName)
                }
            }
            if !links.isEmpty {
                VStack(alignment: .leading, spacing: 0.0) {
                    ForEach(links, id: \.self) { link in
                        Link(destination: link) {
                            HStack {
                                Label(link.host() ?? link.absoluteString, systemImage: "link")
                                    .lineLimit(1)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .foregroundStyle(.tertiary)
                            }
                            .font(.subheadline)
                            .padding(.vertical, 8.0)
                            .contentShape(.rect)
                        }
                    }
                }
            }
        }
        .padding(14.0)
        .background(.fill.quinary, in: .rect(cornerRadius: 18.0, style: .continuous))
    }

    var similarityBadge: some View {
        let similarity = result.header.similarityValue()
        return Text("Action.Match.\(result.header.similarity)")
            .font(.caption.weight(.semibold).monospacedDigit())
            .padding(.horizontal, 8.0)
            .padding(.vertical, 3.0)
            .foregroundStyle(similarity >= 65.0 ? Color.white : Color.primary)
            .background(similarity >= 65.0 ? AnyShapeStyle(.confirm) : AnyShapeStyle(.fill.tertiary),
                        in: .capsule)
    }

    var sourceName: String {
        result.header.indexName
            .replacingOccurrences(of: #"^Index #\d+:\s*"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"\s*-\s*[^-]*$"#, with: "", options: .regularExpression)
    }

    var artistName: String? {
        if let memberName = result.data.memberName {
            return memberName
        }
        if let handle = result.data.xUserHandle {
            return "@\(handle)"
        }
        return nil
    }

    var links: [URL] {
        result.data.externalURLs.compactMap { URL(string: $0) }
    }

    @ViewBuilder
    func field(_ title: LocalizedStringKey, value: String?) -> some View {
        if let value, !value.trimmingCharacters(in: .whitespaces).isEmpty {
            VStack(alignment: .leading, spacing: 2.0) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .textSelection(.enabled)
            }
        }
    }
}
