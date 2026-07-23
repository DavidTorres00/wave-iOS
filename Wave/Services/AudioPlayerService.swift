//
//  AudioPlayerService.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation
import AVFoundation
import MediaPlayer
import UIKit

/// Thin wrapper around AVPlayer that owns playback state, background audio
/// session setup, lock-screen / Control Center integration, and periodic
/// progress reporting. It plays a single item at a time and knows nothing
/// about albums or queues — that ordering lives in PlayerViewModel.
@Observable
nonisolated final class AudioPlayerService: @unchecked Sendable {
    private(set) var isPlaying = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var duration: TimeInterval = 0

    /// When on, a finished song replays itself indefinitely instead of
    /// advancing — toggled from the Now Playing screen.
    var isRepeatOneEnabled = false

    /// Set by PlayerViewModel so lock-screen / Control Center "next" and
    /// "previous" commands can move through the current album's queue.
    var onNext: (@MainActor () -> Void)?
    var onPrevious: (@MainActor () -> Void)?

    private let player = AVPlayer()
    private var timeObserverToken: Any?
    private var notificationObservers: [NSObjectProtocol] = []
    private var currentSong: Song?

    /// Called every second with the current playback time, so callers can
    /// persist progress without polling.
    var onTimeUpdate: (@MainActor (TimeInterval) -> Void)?

    init() {
        configureAudioSession()
        configureRemoteCommandCenter()
        observePlayerTime()
        observeInterruptions()
        observePlaybackEnd()
    }

    // MARK: - Playback control

    func play(song: Song) {
        currentSong = song
        let item = AVPlayerItem(url: song.url)
        player.replaceCurrentItem(with: item)
        duration = song.duration
        currentTime = 0
        player.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    /// Loads a song and seeks to a saved position without starting playback,
    /// used to restore the last session on launch.
    func prepare(song: Song, at position: TimeInterval) {
        currentSong = song
        let item = AVPlayerItem(url: song.url)
        player.replaceCurrentItem(with: item)
        duration = song.duration
        currentTime = position
        isPlaying = false
        seek(to: position)
        updateNowPlayingInfo()
    }

    func resume() {
        guard currentSong != nil else { return }
        player.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func pause() {
        player.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func seek(to time: TimeInterval) {
        let target = CMTime(seconds: time, preferredTimescale: 600)
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = time
        updateNowPlayingInfo()
    }

    // MARK: - Setup

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    private func observePlayerTime() {
        let interval = CMTime(seconds: 1, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }
            let seconds = CMTimeGetSeconds(time)
            guard seconds.isFinite else { return }
            self.currentTime = seconds
            self.updateNowPlayingElapsedTime()
            if let onTimeUpdate = self.onTimeUpdate {
                Task { @MainActor in onTimeUpdate(seconds) }
            }
        }
    }

    private func observeInterruptions() {
        let token = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self,
                  let info = notification.userInfo,
                  let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

            if type == .began {
                self.pause()
            } else if type == .ended, let optionsValue = info[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                if options.contains(.shouldResume) {
                    self.resume()
                }
            }
        }
        notificationObservers.append(token)
    }

    /// Advances to the next track when the current one finishes on its own.
    /// Reuses the same `onNext` hookup as the lock-screen "next" button, so
    /// on the album's last song this naturally does nothing — playback just
    /// stops there instead of looping back to the start.
    private func observePlaybackEnd() {
        let token = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self, notification.object as? AVPlayerItem === self.player.currentItem else { return }

            if self.isRepeatOneEnabled {
                self.seek(to: 0)
                self.resume()
                return
            }

            self.isPlaying = false
            self.updateNowPlayingInfo()
            if let onNext = self.onNext {
                Task { @MainActor in onNext() }
            }
        }
        notificationObservers.append(token)
    }

    private func configureRemoteCommandCenter() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            self?.resume()
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self, let onNext = self.onNext else { return .commandFailed }
            Task { @MainActor in onNext() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self, let onPrevious = self.onPrevious else { return .commandFailed }
            Task { @MainActor in onPrevious() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self, let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            self.seek(to: event.positionTime)
            return .success
        }
    }

    // MARK: - Now Playing Info

    private func updateNowPlayingInfo() {
        guard let currentSong else { return }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: currentSong.title,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let artist = currentSong.artist {
            info[MPMediaItemPropertyArtist] = artist
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        Task {
            if let image = await ArtworkLoader.shared.image(for: currentSong.url) {
                let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
                var updatedInfo = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
                updatedInfo[MPMediaItemPropertyArtwork] = artwork
                MPNowPlayingInfoCenter.default().nowPlayingInfo = updatedInfo
            }
        }
    }

    private func updateNowPlayingElapsedTime() {
        guard var info = MPNowPlayingInfoCenter.default().nowPlayingInfo else { return }
        info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    deinit {
        if let timeObserverToken {
            player.removeTimeObserver(timeObserverToken)
        }
        notificationObservers.forEach(NotificationCenter.default.removeObserver)
    }
}
