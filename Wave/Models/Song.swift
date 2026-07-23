//
//  Song.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// A single playable audio file discovered inside a user-selected folder.
nonisolated struct Song: Identifiable, Hashable {
    let url: URL
    let title: String
    let artist: String?
    let trackNumber: Int?
    let duration: TimeInterval

    var id: URL { url }
}
