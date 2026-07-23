# Wave

A minimalist local audio player for iOS.

Apple doesn't ship a real Music-app alternative for people who just want to play
files they already organized themselves, and the App Store options that do
this well are usually paid. Wave is a small, free, open utility for that gap:
no built-in library, no streaming, no ads — pick a folder and it plays.

> Your music is already organized. Wave just plays it.

## Features

- Pick any folder (or several) from the Files app — no import, no copying.
- Persistent access via security-scoped bookmarks, so you only grant
  permission once per folder.
- Automatic scan of every audio file inside, grouped into albums by folder.
- Playback with next/previous, auto-advance through the album, and an
  optional repeat-one loop.
- Background playback with full lock screen / Control Center integration
  (play, pause, skip, scrub).
- Remembers the last song and position across launches.
- Search across every loaded album by song title or artist.
- Delete an album's files directly from the app to free up device storage.
- Dark, minimal interface with no ads, no accounts, and no unnecessary
  settings.

## Stack

- Swift + SwiftUI, MVVM architecture.
- No third-party dependencies — AVFoundation, MediaPlayer, and
  UniformTypeIdentifiers only.
- Modern Swift concurrency (`async`/`await`, `@Observable`).

## Requirements

- Xcode 26+
- iOS 26.5+

## Getting started

1. Clone the repo.
2. Open `Wave.xcodeproj` in Xcode.
3. Build and run on a simulator or your own device.

## Project structure

```
Wave/
  App/          Entry point
  Models/       Song, Album
  Views/        Screens
  ViewModels/   Library and playback state
  Services/     Bookmarks, scanning, artwork, audio engine, persistence
  Components/   Reusable UI pieces
  Utilities/    Small shared helpers
```

## License

No license yet — all rights reserved by default. Open an issue if you'd like
to use this under a specific license.
