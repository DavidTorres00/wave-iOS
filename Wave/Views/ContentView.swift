//
//  ContentView.swift
//  Wave
//
//  Created by David Torres on 22/07/26.
//

import SwiftUI
import UniformTypeIdentifiers

/// Root screen: the album grid, or the empty state before a folder has
/// been chosen. Hosts the mini player and the folder picker.
struct ContentView: View {
    let library: LibraryViewModel
    let player: PlayerViewModel

    @State private var isPickerPresented = false
    @State private var isNowPlayingPresented = false
    @State private var searchQuery = ""
    @State private var albumPendingDeletion: Album?

    @Environment(\.dismissSearch) private var dismissSearch

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 20)]

    /// Songs across every loaded album whose title or artist matches the
    /// search text, paired with the album they belong to.
    private var searchResults: [(song: Song, album: Album)] {
        guard !searchQuery.isEmpty else { return [] }
        return library.albums.flatMap { album in
            album.songs
                .filter {
                    $0.title.localizedCaseInsensitiveContains(searchQuery)
                        || ($0.artist?.localizedCaseInsensitiveContains(searchQuery) ?? false)
                }
                .map { (song: $0, album: album) }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if library.albums.isEmpty && !library.isScanning {
                    EmptyLibraryView { isPickerPresented = true }
                } else if !searchQuery.isEmpty {
                    if searchResults.isEmpty {
                        ContentUnavailableView.search(text: searchQuery)
                    } else {
                        List(searchResults, id: \.song.id) { result in
                            Button {
                                player.play(song: result.song, in: result.album)
                                dismissSearch()
                            } label: {
                                SongSearchResultRow(song: result.song, album: result.album)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.clear)
                            .listRowSeparatorTint(Color.white.opacity(0.08))
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("¿Qué escucharemos hoy?")
                                .font(.system(size: 21, weight: .semibold, design: .rounded))

                            Text(library.albums.count == 1 ? "1 álbum" : "\(library.albums.count) álbumes")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 4)

                        LazyVGrid(columns: columns, spacing: 24) {
                            ForEach(library.albums) { album in
                                NavigationLink(value: album) {
                                    AlbumGridItem(album: album)
                                }
                                .buttonStyle(ScaleButtonStyle())
                                .contextMenu {
                                    Button(role: .destructive) {
                                        albumPendingDeletion = album
                                    } label: {
                                        Label("Eliminar álbum", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding()
                        .padding(.bottom, 72)
                    }
                }
            }
            .background(WaveBackground())
            // Kept small and inline so it reads as steady app-bar chrome —
            // the greeting above the grid is what carries the "hero" moment.
            .navigationTitle("Wave")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .searchable(
                text: $searchQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Buscar canciones"
            )
            .navigationDestination(for: Album.self) { album in
                AlbumDetailView(album: album, player: player)
            }
            .toolbar {
                // Only shown once a library exists — the empty state already
                // has its own "Seleccionar carpeta" call to action.
                if !library.albums.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            isPickerPresented = true
                        } label: {
                            Image(systemName: "folder.badge.plus")
                        }
                        .accessibilityLabel("Agregar carpeta")
                    }
                }
            }
        }
        // Applied outside the NavigationStack so it stays visible across
        // pushed screens (e.g. AlbumDetailView) instead of disappearing
        // whenever a destination replaces the stack's root content.
        .safeAreaInset(edge: .bottom) {
            if let album = player.currentAlbum, let song = player.currentSong {
                MiniPlayerBar(
                    album: album,
                    song: song,
                    isPlaying: player.isPlaying,
                    hasPrevious: player.hasPrevious,
                    hasNext: player.hasNext,
                    onToggle: { player.togglePlayPause() },
                    onPrevious: { player.playPrevious() },
                    onNext: { player.playNext() },
                    onTap: { isNowPlayingPresented = true }
                )
                .padding(.bottom, 8)
            }
        }
        .preferredColorScheme(.dark)
        .tint(.accentColor)
        .fileImporter(
            isPresented: $isPickerPresented,
            allowedContentTypes: [.folder]
        ) { result in
            if case let .success(url) = result {
                Task { await library.addFolder(url) }
            }
        }
        .sheet(isPresented: $isNowPlayingPresented) {
            NowPlayingView(player: player)
                .preferredColorScheme(.dark)
        }
        .confirmationDialog(
            "¿Eliminar \"\(albumPendingDeletion?.name ?? "")\"?",
            isPresented: Binding(
                get: { albumPendingDeletion != nil },
                set: { isPresented in
                    if !isPresented { albumPendingDeletion = nil }
                }
            ),
            titleVisibility: .visible
        ) {
            Button("Eliminar permanentemente", role: .destructive) {
                if let album = albumPendingDeletion {
                    Task {
                        await library.deleteAlbum(album)
                        player.stopIfPlaying(album: album)
                    }
                }
                albumPendingDeletion = nil
            }
            Button("Cancelar", role: .cancel) {
                albumPendingDeletion = nil
            }
        } message: {
            Text("Esto borra los archivos de audio de esa carpeta del dispositivo. No se puede deshacer.")
        }
        .task {
            await library.restoreSavedFolders()
            player.restoreLastSession(from: library.albums)
        }
    }
}
