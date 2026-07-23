//
//  MiniPlayerBar.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// Persistent bottom bar showing the current song. Tapping it opens the
/// full-screen player; the play/pause button works without leaving the list.
struct MiniPlayerBar: View {
    let album: Album
    let song: Song
    let isPlaying: Bool
    let hasPrevious: Bool
    let hasNext: Bool
    let onToggle: () -> Void
    let onPrevious: () -> Void
    let onNext: () -> Void
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            AlbumArtworkView(album: album, cornerRadius: 6)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(song.artist ?? album.name)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Button {
                Haptics.tap()
                onPrevious()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.footnote)
                    .foregroundStyle(.white)
            }
            .disabled(!hasPrevious)
            .opacity(hasPrevious ? 1 : 0.3)

            Button {
                Haptics.tap()
                onToggle()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .contentTransition(.symbolEffect(.replace))
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
            }
            .padding(.horizontal, 6)

            Button {
                Haptics.tap()
                onNext()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.footnote)
                    .foregroundStyle(.white)
            }
            .disabled(!hasNext)
            .opacity(hasNext ? 1 : 0.3)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.75)
        )
        .shadow(color: .black.opacity(0.3), radius: 12, y: 6)
        .padding(.horizontal, 12)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .animation(.easeInOut(duration: 0.25), value: isPlaying)
    }
}
