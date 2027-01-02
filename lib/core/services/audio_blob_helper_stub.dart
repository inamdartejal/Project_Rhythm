/// Non-web stub for [AudioBlobHelper].
class AudioBlobHelper {
  /// Returns an empty string on non-web platforms where browser Blob URLs do not exist.
  static String createBlobUrl(List<int> bytes, String mimeType) => '';
}
