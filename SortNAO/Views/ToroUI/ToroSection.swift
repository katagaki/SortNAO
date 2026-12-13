//
//  ToroSection.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import SwiftUI

struct ToroSection<Content: View, HeaderContent: View>: View {
    @State var title: LocalizedStringKey?
    @State var titleAttributed: AttributedString?
    @State var footer: LocalizedStringKey?
    @State var contentInsets: EdgeInsets = EdgeInsets(top: 10.0, leading: 16.0, bottom: 10.0, trailing: 16.0)
    @ViewBuilder var content: Content
    @ViewBuilder var header: HeaderContent

    init(
        title: LocalizedStringKey? = nil,
        titleAttributed: AttributedString? = nil,
        footer: LocalizedStringKey? = nil,
        contentInsets: EdgeInsets? = nil,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder header: @escaping () -> HeaderContent
    ) {
        self.title = title
        self.titleAttributed = titleAttributed
        self.footer = footer
        if let contentInsets {
            self.contentInsets = contentInsets
        }
        self.content = content()
        self.header = header()
    }

    init(
        title: LocalizedStringKey? = nil,
        titleAttributed: AttributedString? = nil,
        footer: LocalizedStringKey? = nil,
        contentInsets: EdgeInsets? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) where HeaderContent == EmptyView {
        self.title = title
        self.titleAttributed = titleAttributed
        self.footer = footer
        if let contentInsets {
            self.contentInsets = contentInsets
        }
        self.content = content()
        self.header = EmptyView()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0.0) {
            HStack(spacing: 10.0) {
                Group {
                    if let title {
                        Text(title)
                    } else if let titleAttributed {
                        Text(titleAttributed)
                    } else {
                        Text("Shared.NoTitle")
                    }
                }
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                Spacer(minLength: 8.0)
                header
                    .font(.subheadline)
                    .buttonStyle(.plain)
            }
            .padding(.horizontal, 16.0)
            .padding(.vertical, 12.0)
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: 10.0) {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(contentInsets)
            if let footer {
                Text(footer)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 16.0)
                    .padding(.vertical, 10.0)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(.rect(cornerRadius: 22.0, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22.0, style: .continuous)
                .strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.08), radius: 12.0, y: 6.0)
    }
}
