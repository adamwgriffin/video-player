import CoreMedia

extension CMTime {
  /// A timescale for turning seconds into times: 600 units per second, which
  /// divides evenly by common frame rates such as 24, 25, 30, and 60.
  static let standardTimescale: CMTimeScale = 600
}
