import AVFoundation
import AppKit
import Observation
import UniformTypeIdentifiers

/// Holds the one video the app is showing. Opening another video replaces it.
@Observable
final class VideoModel {
  private(set) var player: Player? {
    didSet { cropTool.player = player }
  }

  /// The crop tool for the current video.
  let cropTool = CropTool()

  /// The video's file name without its extension, for the window title.
  private(set) var title = ""

  /// Whether the window is full screen, when the controls are hidden.
  var isFullScreen = false

  /// Whether a keyboard modifier is held down, which makes the arrow keys skip
  /// instead of step while paused. Kept up to date by the app delegate.
  var skipWhilePaused = false

  /// Whether the movie inspector panel is showing, for the menu item's title.
  var isInspectorShown = false

  /// Whether videos start over when they reach the end. On by default, and
  /// kept when another video is opened.
  var isLooping = true {
    didSet { player?.isLooping = isLooping }
  }

  /// Whether hovering over the seek bar shows a preview of the frame there.
  /// On by default.
  var showsPreviewThumbnails = true

  /// The URL whose security-scoped access was started, so it can be stopped
  /// when the video is replaced or closed. Nil when starting access returned
  /// false, such as when the app could already read the file, because then
  /// there's nothing to stop. The video loads from its own URL either way.
  private var accessedURL: URL?

  /// How far an export has got, from 0 to 1. Nil when nothing is exporting.
  private(set) var exportProgress: Double?

  /// The save dialog's re-encode checkbox. Off by default, and remembered for
  /// the next export while the app is running.
  private var reencodesExports = false

  /// Called after a video starts playing, so the app can show its window.
  var didOpen: (() -> Void)?

  /// Shows the standard macOS open dialog and plays the chosen video.
  func showOpenPanel() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.movie]
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false

    if panel.runModal() == .OK, let url = panel.url {
      open(url)
    }
  }

  /// Plays the video at the URL from the beginning and resets all editing tools
  /// to default. Opening the video that's already showing starts it over. If
  /// that would lose start and end times or a crop, asks first.
  func open(_ url: URL) {
    if hasEdits {
      guard DiscardEditsAlert().run() else { return }
    }
    title = url.deletingPathExtension().lastPathComponent

    player?.queuePlayer.pause()
    accessedURL?.stopAccessingSecurityScopedResource()

    accessedURL = url.startAccessingSecurityScopedResource() ? url : nil
    cropTool.isActive = false
    player = Player(url: url, looping: isLooping)
    player?.queuePlayer.play()
    didOpen?()
  }

  /// Whether the start and end times or crop have been set, which opening a
  /// video would throw away.
  private var hasEdits: Bool {
    player?.isTrimmed == true || cropTool.isActive
  }

  /// Asks where to save, then exports the video trimmed to its start and end
  /// times and cropped to its crop, if either is set. The export is always an
  /// MPEG-4 file, whatever the original is.
  func export() {
    guard let player, exportProgress == nil else { return }

    let savePanel = ExportSavePanel(
      title: title,
      reencodes: reencodesExports,
      reencodeRequired: player.isCropped
    )
    guard let choice = savePanel.run() else { return }
    // When cropping forced the checkbox on, it wasn't a choice, so don't
    // remember it for the next export.
    if !player.isCropped {
      reencodesExports = choice.reencode
    }
    startExport(of: player, to: choice.url, reencode: choice.reencode)
  }

  /// Exports the player's video as MPEG-4 in the background, keeping
  /// exportProgress up to date and showing an alert if it fails.
  private func startExport(of player: Player, to url: URL, reencode: Bool) {
    exportProgress = 0
    Task {
      do {
        try await player.export(
          to: url, as: .mp4, reencode: reencode
        ) { fraction in
          self.exportProgress = fraction
        }
      } catch {
        NSAlert(error: error).runModal()
      }
      exportProgress = nil
    }
  }

  /// Stops playback and releases the video, such as when its window closes.
  func close() {
    player?.queuePlayer.pause()
    player = nil
    cropTool.isActive = false
    accessedURL?.stopAccessingSecurityScopedResource()
    accessedURL = nil
  }
}
