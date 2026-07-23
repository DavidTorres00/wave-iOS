//
//  PlaybackStateStore.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// Remembers which song was playing and how far into it, so Wave can
/// resume exactly where the user left off.
nonisolated enum PlaybackStateStore {
    private struct State: Codable {
        let songURL: URL
        let position: TimeInterval
    }

    private static let defaultsKey = "wave.playback.state"

    static func save(songURL: URL, position: TimeInterval) {
        let state = State(songURL: songURL, position: position)
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }

    static func load() -> (songURL: URL, position: TimeInterval)? {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let state = try? JSONDecoder().decode(State.self, from: data) else { return nil }
        return (state.songURL, state.position)
    }
}
