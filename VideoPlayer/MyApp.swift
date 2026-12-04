import SwiftUI

@main struct MyApp: App {
  @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

  private var videoModel: VideoModel { appDelegate.videoModel }
  private var player: Player? { videoModel.player }

  /// The largest size Finder shows a file's icon at, in pixels: 512 points on
  /// a Retina display.
  private static let finderThumbnailSize = CGSize(width: 1024, height: 1024)

  /// Whether the arrow keys skip ahead or back by several seconds rather than
  /// step by frames: while playing, or while paused with Option held down.
  private var arrowKeysSkip: Bool {
    player?.isPlaying == true || videoModel.skipWhilePaused
  }

  /// The modifier keys for the arrow keys' shortcuts. A menu shortcut only
  /// fires when its modifier keys are exactly the ones held down, so this
  /// includes Option while it's held.
  private var arrowKeyModifiers: EventModifiers {
    videoModel.skipWhilePaused ? .option : []
  }

  var body: some Scene {
    // SwiftUI needs at least one scene, and unlike a Window or WindowGroup this
    // one doesn't open at launch. The player window is managed by AppDelegate.
    Settings { EmptyView() }
      .commands {
        CommandGroup(replacing: .appSettings) {}
        CommandGroup(replacing: .newItem) {
          Button("Open…") { videoModel.showOpenPanel() }
            .keyboardShortcut("o")
        }
        // Greyed out until the video is trimmed or cropped, and while an
        // export is already running.
        CommandGroup(replacing: .importExport) {
          Button("Export…") {
            videoModel.export()
          }
          .disabled(
            !(player?.isTrimmed == true || player?.isCropped == true)
              || videoModel.exportProgress != nil
          )
        }
        // There's nothing to edit, so remove the editing items from the Edit
        // menu. That leaves only Copy.
        CommandGroup(replacing: .undoRedo) {}
        CommandGroup(replacing: .textEditing) {}
        // As in QuickTime Player, Edit > Copy puts the current frame on the
        // clipboard as an image.
        CommandGroup(replacing: .pasteboard) {
          Button("Copy") {
            Task { await player?.copyCurrentFrame() }
          }
          .keyboardShortcut("c")
          .disabled(player == nil)

          // Small enough to paste in as a file's icon in Finder's Get Info
          // window without losing any detail Finder can show. Option-Cmd-C,
          // as a variation of Copy.
          Button("Copy as Thumbnail") {
            Task {
              await player?.copyCurrentFrame(
                maximumSize: Self.finderThumbnailSize)
            }
          }
          .keyboardShortcut("c", modifiers: [.command, .option])
          .disabled(player == nil)
        }
        // Shows or hides the crop tool. The video is only cropped while it's
        // showing, and Export uses that crop in the exported video.
        CommandGroup(after: .pasteboard) {
          Divider()
          Toggle(
            "Crop Tool",
            isOn: Binding(
              get: { videoModel.cropTool.isActive },
              set: { videoModel.cropTool.isActive = $0 }
            )
          )
          .keyboardShortcut("k")
          .disabled(player == nil)
        }
        // Cmd-E matches QuickTime Player's Show
        // Clips, which also previews frames from the video.
        CommandGroup(after: .toolbar) {
          Toggle(
            "Show Preview on Hover",
            isOn: Binding(
              get: { videoModel.showsPreviewThumbnails },
              set: { videoModel.showsPreviewThumbnails = $0 }
            )
          )
          .keyboardShortcut("e")

          // In the View menu, where QuickTime Player keeps its window sizing
          // items, and Cmd-3 matches its Fit to Screen. Greyed out in full
          // screen, where the window can't be resized.
          Button("Fit Video Size") {
            appDelegate.fitWindowToVideo()
          }
          .keyboardShortcut("3")
          .disabled(player == nil || videoModel.isFullScreen)
        }
        // As in QuickTime Player, Cmd-I shows details about the video.
        CommandGroup(after: .windowArrangement) {
          Button(
            videoModel.isInspectorShown
              ? "Hide Movie Inspector" : "Show Movie Inspector"
          ) {
            appDelegate.toggleInspector()
          }
          .keyboardShortcut("i")
          .disabled(player == nil)
        }
        // A menu shortcut works whichever view has focus, so the space bar
        // always toggles playback, as it does in the built-in controls.
        CommandMenu("Playback") {
          Button(player?.isPlaying == true ? "Pause" : "Play") {
            player?.togglePlayback()
          }
          .keyboardShortcut(.space, modifiers: [])
          .disabled(player == nil)

          Button(arrowKeysSkip ? "Skip Forward" : "Step Forward") {
            player?.skipOrStep(forward: true)
          }
          .keyboardShortcut(.rightArrow, modifiers: arrowKeyModifiers)
          .disabled(player == nil)

          Button(arrowKeysSkip ? "Skip Back" : "Step Back") {
            player?.skipOrStep(forward: false)
          }
          .keyboardShortcut(.leftArrow, modifiers: arrowKeyModifiers)
          .disabled(player == nil)

          Divider()

          // I and O are the usual keys for in and out points in video editing
          // apps.
          Button("Set Start") {
            player?.setStartTime()
          }
          .keyboardShortcut("i", modifiers: [])
          .disabled(player == nil)

          Button("Set End") {
            player?.setEndTime()
          }
          .keyboardShortcut("o", modifiers: [])
          .disabled(player == nil)

          Button("Go to Start") {
            player?.goToStartTime()
          }
          .keyboardShortcut("i", modifiers: .shift)
          .disabled(player == nil)

          Button("Go to End") {
            player?.goToEndTime()
          }
          .keyboardShortcut("o", modifiers: .shift)
          .disabled(player == nil)

          // Option-X matches Final Cut Pro's Clear Range. Greyed out when
          // the times are already at the beginning and end of the video.
          Button("Reset Start/End") {
            player?.resetStartAndEndTimes()
          }
          .keyboardShortcut("x", modifiers: .option)
          .disabled(
            player.map { $0.startTime == 0 && $0.endTime == nil } ?? true
          )

          Divider()

          // Shows a checkmark when on. Cmd-L matches QuickTime Player.
          Toggle(
            "Loop",
            isOn: Binding(
              get: { videoModel.isLooping },
              set: { videoModel.isLooping = $0 }
            )
          )
          .keyboardShortcut("l")
        }
      }
  }
}
