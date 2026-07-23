//
//  WaveApp.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI

@main
struct WaveApp: App {
    @State private var library = LibraryViewModel()
    @State private var player = PlayerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(library: library, player: player)
        }
    }
}
