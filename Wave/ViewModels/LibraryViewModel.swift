//
//  LibraryViewModel.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// Owns every music folder the user has added: securing access to each one,
/// scanning them for albums, and re-establishing that access automatically
/// on launch. Folders accumulate — adding a new one doesn't replace the rest.
@Observable
final class LibraryViewModel {
    private(set) var albums: [Album] = []
    private(set) var isScanning = false

    /// Folders currently holding a security-scoped access grant. Kept open
    /// for the app's lifetime so playback can read files inside them.
    private var accessingURLs: [URL] = []

    /// Called once at launch to silently reconnect to every previously added folder.
    /// BookmarkStore.resolveAll() already starts security-scoped access on
    /// every URL it returns, so there's nothing further to request here.
    func restoreSavedFolders() async {
        accessingURLs.append(contentsOf: BookmarkStore.resolveAll())
        await rescan()
    }

    /// Called after the user picks a new folder via the document picker.
    /// Adds it alongside whatever folders are already in the library.
    func addFolder(_ url: URL) async {
        guard !accessingURLs.contains(where: { $0.path == url.path }) else { return }
        // Access must be granted before the bookmark is created, otherwise
        // the saved bookmark fails to resolve on the next app launch.
        guard url.startAccessingSecurityScopedResource() else { return }
        try? BookmarkStore.addFolder(url)
        accessingURLs.append(url)
        await rescan()
    }

    /// Permanently deletes this album's audio files from disk to free up
    /// device storage, then refreshes the library so it drops off the list.
    /// Irreversible — the view layer is responsible for confirming first.
    func deleteAlbum(_ album: Album) async {
        for song in album.songs {
            try? FileManager.default.removeItem(at: song.url)
        }
        await rescan()
    }

    private func rescan() async {
        isScanning = true
        var combined: [Album] = []
        for url in accessingURLs {
            combined.append(contentsOf: await LibraryScanner.scan(rootURL: url))
        }
        albums = combined.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        isScanning = false
    }
}
