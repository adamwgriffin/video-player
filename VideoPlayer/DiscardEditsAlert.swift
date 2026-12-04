import AppKit

/// Warns that opening a video will lose the start and end times and crop set
/// on the current one, and asks whether to go ahead.
struct DiscardEditsAlert {
  /// Shows the alert and waits for the person to choose. Returns true if they
  /// choose to open the video, or false if they cancel.
  func run() -> Bool {
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = "Open video?"
    alert.informativeText =
      "The start/end times and crop you’ve set for the current video "
      + "will be lost."
    alert.addButton(withTitle: "Open")
    alert.addButton(withTitle: "Cancel")

    // The request to open can arrive while another app, such as Finder, is in
    // front.
    NSApp.activate()
    return alert.runModal() == .alertFirstButtonReturn
  }
}
