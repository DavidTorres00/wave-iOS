//
//  PlayerViewModel.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// Drives playback for whichever album is currently open: knows the song
/// order, handles next/previous, and keeps the last position persisted.
@Observable
final class PlayerViewModel {
    private(set) var currentAlbum: Album?
    private(set) var currentSong: Song?

    var isPlaying: Bool { audioService.isPlaying }
    var currentTime: TimeInterval { audioService.currentTime }
    var duration: TimeInterval { audioService.duration }
    var isRepeatOneEnabled: Bool { audioService.isRepeatOneEnabled }

    private let audioService = AudioPlayerService()

    init() {
        audioService.onNext = { [weak self] in self?.playNext() }
        audioService.onPrevious = { [weak self] in self?.playPrevious() }
        audioService.onTimeUpdate = { [weak self] time in
            guard let song = self?.currentSong else { return }
            PlaybackStateStore.save(songURL: song.url, position: time)
        }
    }

    func play(song: Song, in album: Album) {
        currentAlbum = album
        currentSong = song
        audioService.play(song: song)
    }

    func togglePlayPause() {
        guard currentSong != nil else { return }
        audioService.togglePlayPause()
    }

    func toggleRepeatOne() {
        audioService.isRepeatOneEnabled.toggle()
    }

    /// Clears the mini player when the album it's showing gets deleted, so
    /// it doesn't keep pointing at audio files that no longer exist.
    func stopIfPlaying(album: Album) {
        guard currentAlbum?.id == album.id else { return }
        audioService.pause()
        currentAlbum = nil
        currentSong = nil
    }

    /// The current song's position within its album, when both are known.
    private var currentIndex: Int? {
        guard let album = currentAlbum, let song = currentSong else { return nil }
        return album.songs.firstIndex(of: song)
    }

    func playNext() {
        guard let album = currentAlbum, let index = currentIndex,
              index + 1 < album.songs.count else { return }
        play(song: album.songs[index + 1], in: album)
    }

    func playPrevious() {
        guard let album = currentAlbum, let index = currentIndex,
              index - 1 >= 0 else { return }
        play(song: album.songs[index - 1], in: album)
    }

    var hasNext: Bool {
        guard let album = currentAlbum, let index = currentIndex else { return false }
        return index + 1 < album.songs.count
    }

    var hasPrevious: Bool {
        guard let index = currentIndex else { return false }
        return index > 0
    }

    func seek(to time: TimeInterval) {
        audioService.seek(to: time)
    }

    /// Restores the last played song and position from a previous session,
    /// loading it silently (no auto-play) once the matching album is found.
    func restoreLastSession(from albums: [Album]) {
        guard let saved = PlaybackStateStore.load() else { return }
        for album in albums {
            if let song = album.songs.first(where: { $0.url == saved.songURL }) {
                currentAlbum = album
                currentSong = song
                audioService.prepare(song: song, at: saved.position)
                return
            }
        }
    }
}
