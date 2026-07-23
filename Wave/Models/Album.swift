//
//  Album.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// A folder containing audio files, treated as an album. Songs are ordered
/// by track number when available, falling back to filename order.
nonisolated struct Album: Identifiable, Hashable {
    let folderURL: URL
    let name: String
    let songs: [Song]

    var id: URL { folderURL }

    init(folderURL: URL, songs: [Song]) {
        self.folderURL = folderURL
        self.name = folderURL.lastPathComponent
        self.songs = songs.sorted { lhs, rhs in
            switch (lhs.trackNumber, rhs.trackNumber) {
            case let (l?, r?) where l != r:
                return l < r
            case (nil, _?):
                return false
            case (_?, nil):
                return true
            default:
                return lhs.url.lastPathComponent.localizedStandardCompare(rhs.url.lastPathComponent) == .orderedAscending
            }
        }
    }
}
