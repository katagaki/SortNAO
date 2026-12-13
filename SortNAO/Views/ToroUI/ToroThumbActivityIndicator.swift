//
//  ToroThumbActivityIndicator.swift
//  SortNAO
//
//  Created by シン・ジャスティン on 2025/03/16.
//

import SwiftUI

struct ToroThumbActivityIndicator: View {
    var label: LocalizedStringKey?
    var completed: Int = 0
    var total: Int = 0

    @ScaledMetric(relativeTo: .title2) var diameter: CGFloat = 60.0
    @ScaledMetric(relativeTo: .title2) var lineWidth: CGFloat = 5.0

    var fraction: Double {
        guard total > 0 else { return 0.0 }
        return min(max(Double(completed) / Double(total), 0.0), 1.0)
    }

    var remaining: Int { max(total - completed, 0) }

    var body: some View {
        Group {
            if total > 0 {
                ZStack {
                    Circle()
                        .stroke(.secondary.opacity(0.3), lineWidth: lineWidth)
                    Circle()
                        .trim(from: 0.0, to: fraction)
                        .stroke(Color.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                        .rotationEffect(.degrees(-90.0))
                        .animation(.smooth, value: fraction)
                    Text(remaining, format: .number)
                        .font(.callout.weight(.semibold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .contentTransition(.numericText(value: Double(remaining)))
                        .animation(.smooth, value: remaining)
                        .padding(lineWidth * 1.5)
                }
                .padding(lineWidth * 1.5)
            } else {
                ProgressView()
                    .controlSize(.large)
            }
        }
        .frame(width: diameter, height: diameter)
        .toroGlass(in: .circle)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label ?? "Progress.Working"))
        .accessibilityValue(total > 0 ? Text(fraction, format: .percent.precision(.fractionLength(0))) : Text(""))
        .accessibilityHint(total > 0 ? Text("Progress.Remaining.\(remaining)") : Text(""))
        .accessibilityAddTraits(.updatesFrequently)
    }
}
