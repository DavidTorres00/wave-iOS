//
//  SongRow.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// One row in an album's track list. Highlights when it's the song
/// currently loaded in the player.
struct SongRow: View {
    let song: Song
    let index: Int
    let isCurrent: Bool
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 16) {
            Group {
                if isCurrent {
                    Image(systemName: isPlaying ? "waveform" : "pause.fill")
                        .foregroundStyle(Color.accentColor)
                        .symbolEffect(.variableColor.iterative, isActive: isPlaying)
                } else {
                    Text("\(index + 1)")
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
            .font(.subheadline.monospacedDigit())
            .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.body)
                    .foregroundStyle(isCurrent ? .white : .white.opacity(0.9))
                    .lineLimit(1)

                if let artist = song.artist {
                    Text(artist)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(TimeFormatter.format(song.duration))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isCurrent ? Color.accentColor.opacity(0.12) : Color.clear)
        )
        .contentShape(Rectangle())
    }
}
