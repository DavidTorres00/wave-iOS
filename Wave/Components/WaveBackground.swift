//
//  WaveBackground.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// The app's signature backdrop: a solid dark wine top half that eases
/// smoothly into near-black by the bottom, echoing the app icon's palette.
struct WaveBackground: View {
    private let wine = (r: 0.30, g: 0.05, b: 0.13)
    private let deep = (r: 0.03, g: 0.01, b: 0.02)

    /// Where the solid wine region ends and the fade begins.
    private let fadeStart = 0.35
    private let steps = 12

    private var stops: [Gradient.Stop] {
        var result: [Gradient.Stop] = [.init(color: color(at: 0), location: 0)]

        for i in 0...steps {
            let progress = Double(i) / Double(steps)
            // Smoothstep easing so the fade has no visible kink where it starts.
            let eased = progress * progress * (3 - 2 * progress)
            let location = fadeStart + (1 - fadeStart) * progress
            result.append(.init(color: color(at: eased), location: location))
        }

        return result
    }

    private func color(at t: Double) -> Color {
        Color(
            red: wine.r + (deep.r - wine.r) * t,
            green: wine.g + (deep.g - wine.g) * t,
            blue: wine.b + (deep.b - wine.b) * t
        )
    }

    var body: some View {
        LinearGradient(gradient: Gradient(stops: stops), startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
