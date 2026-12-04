import AppKit
import Observation

/// The state of a crop tool over a video: whether it's showing, the shape the
/// crop is held to, and sizes typed into its fields but not applied yet. The
/// crop itself is kept on the player, which exports with it.
@Observable
final class CropTool {
  /// The player whose video is being cropped, or nil when there's no video.
  var player: Player?

  /// Where a new crop starts: inset 10% from each edge of the picture, so its
  /// handles aren't on the edge of the video and are easy to grab.
  private static let initialCrop = CGRect(
    x: 0.1, y: 0.1, width: 0.8, height: 0.8)

  /// Whether the crop tool is showing over the video. The video is only
  /// cropped while it is: showing it starts a new crop, inset from the edges
  /// of the picture, and hiding it removes the crop.
  var isActive = false {
    didSet {
      if isActive, !oldValue {
        aspectRatio = .custom
        player?.setCrop(Self.initialCrop)
      }
      // Hiding the tool removes the crop, and its text fields, so anything
      // typed but not applied is dropped too.
      if !isActive, oldValue {
        player?.removeCrop()
        pendingWidth = nil
        pendingHeight = nil
      }
    }
  }

  /// The shape the crop is held to, chosen in the crop toolbar. Choosing one
  /// reshapes the current crop to fit it.
  var aspectRatio: CropAspectRatio = .custom {
    didSet {
      guard let player, let videoSize = player.info?.pixelSize else { return }
      let wholePicture = CGRect(x: 0, y: 0, width: 1, height: 1)
      player.setCrop(
        aspectRatio.fit(
          player.cropRect ?? wholePicture, videoSize: videoSize))
    }
  }

  /// The crop's size in the video's pixels, or nil until the video's size is
  /// known. With no crop set, it's the whole picture.
  var pixelSize: CGSize? {
    guard let player, let videoSize = player.info?.pixelSize else { return nil }
    let crop = player.cropRect ?? CGRect(x: 0, y: 0, width: 1, height: 1)
    return CGSize(
      width: crop.width * videoSize.width,
      height: crop.height * videoSize.height)
  }

  /// Sets the crop's width or height in the video's pixels. With a ratio
  /// chosen, the other side follows to keep that shape.
  func setSize(width: CGFloat? = nil, height: CGFloat? = nil) {
    guard let player, let videoSize = player.info?.pixelSize else { return }
    let crop = player.cropRect ?? CGRect(x: 0, y: 0, width: 1, height: 1)
    player.setCrop(
      aspectRatio.resized(
        crop, width: width, height: height, videoSize: videoSize))
  }

  /// A width or height typed into the crop toolbar but not applied yet. Text
  /// fields update their value with every keystroke, so typed values wait
  /// here until editing ends.
  private var pendingWidth: Int?
  private var pendingHeight: Int?

  /// The crop's width for the crop toolbar's field: what's been typed, if
  /// anything, otherwise the crop's actual width.
  var widthField: Int {
    get { pendingWidth ?? Int((pixelSize?.width ?? 0).rounded()) }
    // Fields write their value when editing starts and just after it ends,
    // not only when typed into. Only count a value written during editing that
    // differs from the crop's actual size, so those writes aren't applied.
    set {
      guard isEditingText else { return }
      let actual = Int((pixelSize?.width ?? 0).rounded())
      pendingWidth = newValue == actual ? nil : newValue
    }
  }

  /// The crop's height for the crop toolbar's field: what's been typed, if
  /// anything, otherwise the crop's actual height.
  var heightField: Int {
    get { pendingHeight ?? Int((pixelSize?.height ?? 0).rounded()) }
    set {
      guard isEditingText else { return }
      let actual = Int((pixelSize?.height ?? 0).rounded())
      pendingHeight = newValue == actual ? nil : newValue
    }
  }

  /// Whether a text field has keyboard focus right now. Read from AppKit each
  /// time rather than kept as a copy, so it can't fall out of step.
  private var isEditingText: Bool {
    NSApp.keyWindow?.firstResponder is NSText
  }

  /// Applies whatever has been typed into the crop toolbar's fields. Called
  /// when focus leaves a field, however it leaves, and when Return is pressed.
  func applyPendingSize() {
    if let width = pendingWidth {
      pendingWidth = nil
      setSize(width: CGFloat(width))
    }
    if let height = pendingHeight {
      pendingHeight = nil
      setSize(height: CGFloat(height))
    }
  }
}
