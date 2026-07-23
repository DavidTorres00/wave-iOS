//
//  AlbumDetailView.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// Track listing for one album. Tapping a song starts it playing right away.
struct AlbumDetailView: View {
    let album: Album
    let player: PlayerViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(spacing: 12) {
                    AlbumArtworkView(album: album, cornerRadius: 16)
                        .frame(maxWidth: 220)
                        .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
                        .shadow(color: Color.accentColor.opacity(0.15), radius: 24, y: 0)

                    VStack(spacing: 4) {
                        Text(album.name)
                            .font(.title3.weight(.semibold))
                            .multilineTextAlignment(.center)
                        Text("\(album.songs.count) canciones")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 0) {
                    ForEach(Array(album.songs.enumerated()), id: \.element.id) { index, song in
                        Button {
                            Haptics.tap()
                            player.play(song: song, in: album)
                        } label: {
                            SongRow(
                                song: song,
                                index: index,
                                isCurrent: player.currentSong == song,
                                isPlaying: player.isPlaying
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                        if index < album.songs.count - 1 {
                            Divider()
                                .overlay(Color.white.opacity(0.08))
                                .padding(.horizontal, 10)
                        }
                    }
                }
            }
            .padding()
            .padding(.bottom, 72)
        }
        .background(WaveBackground())
        .navigationTitle(album.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
