import AVKit
import AppKit

/// Sizes and places a window that shows a video. The window starts at the top
/// left of the screen, a fraction of the screen's width, and can shrink to fit
/// the video it shows.
struct VideoWindowSizer {
  /// How much of the screen's width the window starts at, such as 0.9 for
  /// 90%.
  let initialWidthFraction: CGFloat

  /// Gives the window its starting size and puts it at the top left of the
  /// main screen, just below the menu bar. `aspectRatio` is the starting
  /// shape, width divided by height, such as 16 / 9. If there's no screen to
  /// measure, the window's content is given `fallbackSize` instead.
  func placeInitially(
    _ window: NSWindow,
    aspectRatio: CGFloat = 16 / 9,
    fallbackSize: NSSize = NSSize(width: 800, height: 450)
  ) {
    // visibleFrame excludes the menu bar and Dock.
    guard let visibleFrame = NSScreen.main?.visibleFrame else {
      window.setContentSize(fallbackSize)
      return
    }
    window.setContentSize(
      initialSize(in: visibleFrame, aspectRatio: aspectRatio))
    window.setFrameTopLeftPoint(
      NSPoint(x: visibleFrame.minX, y: visibleFrame.maxY))
  }

  /// Shrinks the window so its video fills it, removing the bars beside or
  /// above and below the picture, as if the bottom right corner had been
  /// dragged in. The top left corner stays put, and the window is never made
  /// larger or smaller than its minimum.
  func fitToVideo(_ window: NSWindow) {
    guard !window.styleMask.contains(.fullScreen),
      let playerView = Self.playerView(in: window.contentView)
    else { return }
    let bounds = playerView.bounds
    let videoBounds = playerView.videoBounds
    let excess = CGSize(
      width: max(bounds.width - videoBounds.width, 0),
      height: max(bounds.height - videoBounds.height, 0))
    guard excess.width > 0 || excess.height > 0 else { return }
    window.setFrame(Self.frame(of: window, shrunkBy: excess), display: true)
  }

  /// The window's frame made smaller by the given amount, but no smaller than
  /// its minimum, with its top left corner where it is.
  private static func frame(
    of window: NSWindow, shrunkBy excess: CGSize
  ) -> NSRect {
    let minimumSize = window.frameRect(
      forContentRect: NSRect(origin: .zero, size: window.contentMinSize)
    ).size
    let frame = window.frame
    var newFrame = frame
    newFrame.size.width = max(frame.width - excess.width, minimumSize.width)
    newFrame.size.height = max(frame.height - excess.height, minimumSize.height)
    // The origin is the bottom left corner, so raise it by as much as the
    // height shrank to keep the top left corner where it is.
    newFrame.origin.y = frame.maxY - newFrame.height
    return newFrame
  }

  /// The view showing the video, found by searching the view and its
  /// subviews.
  private static func playerView(in view: NSView?) -> AVPlayerView? {
    guard let view else { return nil }
    if let playerView = view as? AVPlayerView {
      return playerView
    }
    for subview in view.subviews {
      if let playerView = playerView(in: subview) {
        return playerView
      }
    }
    return nil
  }

  /// The starting fraction of the screen's width, at the given shape, but
  /// never taller than the screen.
  private func initialSize(
    in visibleFrame: NSRect, aspectRatio: CGFloat
  ) -> NSSize {
    let width = visibleFrame.width * initialWidthFraction
    let height = min(width / aspectRatio, visibleFrame.height)
    return NSSize(width: width, height: height)
  }
}
