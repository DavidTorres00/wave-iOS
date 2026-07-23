//
//  BookmarkStore.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation

/// Persists security-scoped bookmarks to every folder the user has added so
/// Wave can access all of them again on future launches without re-prompting.
nonisolated enum BookmarkStore {
    private static let defaultsKey = "wave.library.bookmarks"

    /// Creates the bookmark while `url`'s security-scoped access is active —
    /// generating it outside that scope produces bookmark data that looks
    /// fine now but fails to resolve on the next app launch.
    static func addFolder(_ url: URL) throws {
        var bookmarks = rawBookmarks()
        let data = try url.bookmarkData(
            options: [],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )
        bookmarks.append(data)
        UserDefaults.standard.set(bookmarks, forKey: defaultsKey)
    }

    /// Resolves every saved bookmark, transparently refreshing any the
    /// system reports as stale. Only returns folders where security-scoped
    /// access was actually granted — the caller can use them immediately
    /// without calling startAccessingSecurityScopedResource again.
    static func resolveAll() -> [URL] {
        var urls: [URL] = []
        var refreshed: [Data] = []
        var needsRewrite = false

        for data in rawBookmarks() {
            var isStale = false
            guard let url = try? URL(
                resolvingBookmarkData: data,
                options: [],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ), url.startAccessingSecurityScopedResource() else { continue }

            urls.append(url)

            if isStale, let refreshedData = try? url.bookmarkData(
                options: [],
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            ) {
                refreshed.append(refreshedData)
                needsRewrite = true
            } else {
                refreshed.append(data)
            }
        }

        if needsRewrite {
            UserDefaults.standard.set(refreshed, forKey: defaultsKey)
        }

        return urls
    }

    private static func rawBookmarks() -> [Data] {
        UserDefaults.standard.array(forKey: defaultsKey) as? [Data] ?? []
    }
}
