//
//  NowPlayingView.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

/// Full-screen player: artwork, transport controls, and a scrubbable
/// progress bar. Presented as a sheet over the album/library views.
struct NowPlayingView: View {
    let player: PlayerViewModel

    @State private var isScrubbing = false
    @State private var scrubTime: TimeInterval = 0

    var body: some View {
        VStack(spacing: 32) {
            Capsule()
                .fill(Color.white.opacity(0.2))
                .frame(width: 36, height: 5)
                .padding(.top, 8)

            Spacer()

            if let album = player.currentAlbum {
                AlbumArtworkView(album: album, cornerRadius: 16)
                    .frame(maxWidth: 320)
                    .shadow(color: .black.opacity(0.45), radius: 26, y: 14)
                    .shadow(color: Color.accentColor.opacity(0.25), radius: 32, y: 0)
            }

            if let song = player.currentSong {
                VStack(spacing: 6) {
                    Text(song.title)
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                    if let artist = song.artist {
                        Text(artist)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal)
            }

            VStack(spacing: 8) {
                Slider(
                    value: Binding(
                        get: { isScrubbing ? scrubTime : player.currentTime },
                        set: { scrubTime = $0 }
                    ),
                    in: 0...max(player.duration, 1),
                    onEditingChanged: { editing in
                        isScrubbing = editing
                        if !editing {
                            player.seek(to: scrubTime)
                        }
                    }
                )
                .tint(.accentColor)

                HStack {
                    Text(TimeFormatter.format(isScrubbing ? scrubTime : player.currentTime))
                    Spacer()
                    Text(TimeFormatter.format(player.duration))
                }
                .font(.caption.monospacedDigit())
                .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.horizontal)

            HStack(spacing: 48) {
                Button {
                    Haptics.tap()
                    player.playPrevious()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.title2)
                }
                .disabled(!player.hasPrevious)
                .opacity(player.hasPrevious ? 1 : 0.3)

                Button {
                    Haptics.tap()
                    player.togglePlayPause()
                } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .contentTransition(.symbolEffect(.replace))
                        .font(.system(size: 64))
                        .foregroundStyle(Color.accentColor)
                }

                Button {
                    Haptics.tap()
                    player.playNext()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.title2)
                }
                .disabled(!player.hasNext)
                .opacity(player.hasNext ? 1 : 0.3)
            }
            .foregroundStyle(.white)
            .animation(.easeOut(duration: 0.2), value: player.hasPrevious)
            .animation(.easeOut(duration: 0.2), value: player.hasNext)

            Button {
                Haptics.tap()
                player.toggleRepeatOne()
            } label: {
                Image(systemName: "repeat.1")
                    .font(.subheadline)
                    .foregroundStyle(player.isRepeatOneEnabled ? Color.accentColor : .white.opacity(0.4))
            }

            Spacer()
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WaveBackground())
    }
}
