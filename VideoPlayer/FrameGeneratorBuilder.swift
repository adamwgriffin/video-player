import AVFoundation

/// Builds an image generator that makes exact frames of a video at full
/// resolution, cropped the same way an export is if a crop is set.
struct FrameGeneratorBuilder {
  let asset: AVAsset
  /// The part of the picture to keep, as fractions of its width and height
  /// measured from its top left. Nil keeps the whole picture.
  let cropRect: CGRect?
  /// The largest the frames can be, in pixels. Larger frames are scaled down
  /// to fit, keeping their shape. Zero, the default, keeps full resolution.
  var maximumSize = CGSize.zero

  func build() async throws -> AVAssetImageGenerator {
    let generator = AVAssetImageGenerator(asset: asset)
    // Ignored when there's a crop, whose composition turns the picture
    // upright itself.
    generator.appliesPreferredTrackTransform = true
    // Exactly the frame asked for, not the nearest keyframe.
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    generator.maximumSize = maximumSize

    if let cropRect {
      generator.videoComposition = try await CropCompositionBuilder(
        asset: asset, crop: cropRect
      ).build()
    }
    return generator
  }
}
