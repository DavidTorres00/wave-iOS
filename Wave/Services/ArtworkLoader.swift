//
//  ArtworkLoader.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import Foundation
import AVFoundation
import UIKit

/// Extracts embedded cover art from a song's first track, on demand and
/// cached in memory so scrolling album lists stays smooth.
actor ArtworkLoader {
    static let shared = ArtworkLoader()

    private var cache: [URL: UIImage?] = [:]

    func image(for songURL: URL) async -> UIImage? {
        if let cached = cache[songURL] {
            return cached
        }

        let asset = AVURLAsset(url: songURL)
        let image = await extractArtwork(from: asset)
        cache[songURL] = image
        return image
    }

    private func extractArtwork(from asset: AVURLAsset) async -> UIImage? {
        guard let metadata = try? await asset.load(.commonMetadata) else { return nil }

        for item in metadata where item.commonKey == .commonKeyArtwork {
            if let data = try? await item.load(.dataValue), let image = UIImage(data: data) {
                return image
            }
        }

        return nil
    }
}
