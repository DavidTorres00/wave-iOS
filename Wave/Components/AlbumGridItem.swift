//
//  AlbumGridItem.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// One tile in the album grid: cover art plus name and track count.
struct AlbumGridItem: View {
    let album: Album

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AlbumArtworkView(album: album)
                .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
                .shadow(color: Color.accentColor.opacity(0.12), radius: 16, y: 0)

            Text(album.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)

            Text("\(album.songs.count) canciones")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}
