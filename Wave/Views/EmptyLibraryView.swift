//
//  EmptyLibraryView.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// The very first thing a new user sees: no folder chosen yet.
struct EmptyLibraryView: View {
    let onSelectFolder: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.25))
                    .frame(width: 90, height: 90)
                    .blur(radius: 24)

                Image(systemName: "waveform")
                    .font(.system(size: 44, weight: .thin))
                    .foregroundStyle(Color.accentColor)
            }

            VStack(spacing: 10) {
                Text("Wave")
                    .font(.system(size: 34, weight: .bold, design: .rounded))

                VStack(spacing: 2) {
                    Text("Tu música ya está organizada.")
                        .font(.subheadline.weight(.medium))
                    Text("Wave simplemente la reproduce.")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .multilineTextAlignment(.center)

            Button(action: onSelectFolder) {
                Text("Seleccionar carpeta")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(Color.accentColor, in: Capsule())
                    .shadow(color: Color.accentColor.opacity(0.4), radius: 16, y: 6)
            }
            .padding(.top, 12)

            Spacer()
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
