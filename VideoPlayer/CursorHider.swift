import AppKit

/// Hides the mouse pointer once the mouse has been still for a while, such as
/// while a video plays full screen. The system shows the pointer again as soon
/// as the mouse moves.
final class CursorHider {
  /// How long the mouse has to be still before the pointer hides.
  let delay: Duration

  private var mouseMovedMonitor: Any?
  private var hideTask: Task<Void, Never>?

  init(delay: Duration = .seconds(2)) {
    self.delay = delay
  }

  /// Starts watching the mouse, hiding the pointer whenever it's been still
  /// for `delay`.
  func start() {
    guard mouseMovedMonitor == nil else { return }
    mouseMovedMonitor = NSEvent.addLocalMonitorForEvents(
      matching: .mouseMoved
    ) { [weak self] event in
      MainActor.assumeIsolated { self?.scheduleHide() }
      return event
    }
  }

  /// Stops watching the mouse, and cancels a hide that's counting down.
  func stop() {
    if let mouseMovedMonitor {
      NSEvent.removeMonitor(mouseMovedMonitor)
    }
    mouseMovedMonitor = nil
    hideTask?.cancel()
    hideTask = nil
  }

  /// Hides the pointer right away, without waiting for the mouse to be still.
  func hideNow() {
    NSCursor.setHiddenUntilMouseMoves(true)
  }

  /// Restarts the countdown to hiding the pointer.
  private func scheduleHide() {
    hideTask?.cancel()
    hideTask = Task {
      try? await Task.sleep(for: delay)
      guard !Task.isCancelled else { return }
      hideNow()
    }
  }
}
