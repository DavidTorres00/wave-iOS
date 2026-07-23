//
//  LibraryScanner.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation
import AVFoundation

/// Walks a root folder and groups every audio file it finds by its
/// containing directory, turning each directory into an Album. Callers
/// combining results from multiple roots are expected to sort afterward.
nonisolated enum LibraryScanner {
    static func scan(rootURL: URL) async -> [Album] {
        let filesByFolder = collectAudioFilesByFolder(rootURL: rootURL)

        var albums: [Album] = []
        for (folder, fileURLs) in filesByFolder {
            var songs: [Song] = []
            for fileURL in fileURLs {
                if let song = await loadSong(from: fileURL) {
                    songs.append(song)
                }
            }
            guard !songs.isEmpty else { continue }
            albums.append(Album(folderURL: folder, songs: songs))
        }

        return albums
    }

    /// Blocking directory traversal, kept in a synchronous function since
    /// FileManager's enumerator is not safe to drive directly from async code.
    private static func collectAudioFilesByFolder(rootURL: URL) -> [URL: [URL]] {
        guard let enumerator = FileManager.default.enumerator(
            at: rootURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return [:] }

        var filesByFolder: [URL: [URL]] = [:]

        for case let fileURL as URL in enumerator {
            let isDirectory = (try? fileURL.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
            guard !isDirectory, AudioFileType.isAudioFile(fileURL) else { continue }

            let folder = fileURL.deletingLastPathComponent()
            filesByFolder[folder, default: []].append(fileURL)
        }

        return filesByFolder
    }

    private static func loadSong(from url: URL) async -> Song? {
        let asset = AVURLAsset(url: url)

        let duration: TimeInterval
        if let loadedDuration = try? await asset.load(.duration), loadedDuration.isValid {
            duration = CMTimeGetSeconds(loadedDuration)
        } else {
            duration = 0
        }

        var title = url.deletingPathExtension().lastPathComponent
        var artist: String?

        if let metadata = try? await asset.load(.commonMetadata) {
            for item in metadata {
                guard let key = item.commonKey else { continue }
                switch key {
                case .commonKeyTitle:
                    if let value = try? await item.load(.stringValue), !value.isEmpty {
                        title = value
                    }
                case .commonKeyArtist:
                    if let value = try? await item.load(.stringValue), !value.isEmpty {
                        artist = value
                    }
                default:
                    break
                }
            }
        }

        // Track order relies on filename sorting (e.g. "01 - Song.mp3") rather
        // than embedded track-number metadata, which varies across formats.
        return Song(url: url, title: title, artist: artist, trackNumber: nil, duration: duration)
    }
}
