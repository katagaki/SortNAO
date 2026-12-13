//
//  BottomAccessoryBar.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/15.
//

import SwiftUI

struct BottomAccessoryBar<Buttons: View>: ViewModifier {
    @ViewBuilder var buttons: Buttons

    var bar: some View {
        ToroGlassContainer(spacing: 20.0) {
            HStack(alignment: .top, spacing: 16.0) {
                buttons
            }
        }
        .padding(.horizontal, 16.0)
        .padding(.vertical, 10.0)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .safeAreaBar(edge: .bottom, spacing: 0.0) {
                    bar
                }
                .scrollEdgeEffectStyle(.soft, for: .bottom)
        } else {
            content
            #if !targetEnvironment(macCatalyst)
                .safeAreaInset(edge: .bottom, spacing: 0.0) {
                    BlurGradient()
                        .background(
                            .linearGradient(
                                stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: Color(uiColor: .systemBackground).opacity(0.0), location: 0.6),
                                    .init(color: Color(uiColor: .systemBackground), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom)
                        )
                        .frame(maxWidth: .infinity, minHeight: 180.0, maxHeight: 180.0)
                        .allowsHitTesting(false)
                }
                .ignoresSafeArea(.all, edges: .bottom)
            #endif
                .safeAreaInset(edge: .bottom, spacing: 0.0) {
                    bar
                }
        }
    }
}

extension View {
    func bottomAccessoryBar<Buttons: View>(@ViewBuilder buttons: () -> Buttons) -> some View {
        self.modifier(BottomAccessoryBar(buttons: buttons))
    }
}
