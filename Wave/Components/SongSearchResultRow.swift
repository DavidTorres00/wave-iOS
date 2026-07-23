//
//  SongSearchResultRow.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// One search hit: the song plus which album it lives in, so results found
/// across different albums stay easy to tell apart.
struct SongSearchResultRow: View {
    let song: Song
    let album: Album

    var body: some View {
        HStack(spacing: 12) {
            AlbumArtworkView(album: album, cornerRadius: 6)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text([song.artist, album.name].compactMap { $0 }.joined(separator: " • "))
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
            }

            Spacer()

            Text(TimeFormatter.format(song.duration))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
