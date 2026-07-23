//
//  AudioFileType.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation
import UniformTypeIdentifiers

/// Recognizes files that AVFoundation can play, so the scanner only picks up audio.
nonisolated enum AudioFileType {
    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "m4b", "aac", "wav", "aiff", "aif", "flac", "caf"
    ]

    static func isAudioFile(_ url: URL) -> Bool {
        supportedExtensions.contains(url.pathExtension.lowercased())
    }
}
