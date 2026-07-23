//
//  AlbumArtworkView.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI
import UIKit

/// Square cover art for an album, loaded asynchronously from the first
/// song's embedded artwork. Falls back to a plain music-note glyph.
struct AlbumArtworkView: View {
    let album: Album
    var cornerRadius: CGFloat = 12

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.08))

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Image(systemName: "music.note")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(.white.opacity(0.35))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.75)
        )
        .task(id: album.id) {
            guard let firstSong = album.songs.first else { return }
            image = await ArtworkLoader.shared.image(for: firstSong.url)
        }
    }
}
