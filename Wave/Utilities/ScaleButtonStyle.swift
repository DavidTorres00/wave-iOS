//
//  ScaleButtonStyle.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// A subtle press-down scale, used on album tiles and track rows so taps
/// feel tactile instead of flat.
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
