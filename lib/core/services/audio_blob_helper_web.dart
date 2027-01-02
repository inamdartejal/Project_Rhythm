import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Web implementation of [AudioBlobHelper] using browser Blob URLs.
class AudioBlobHelper {
  /// Creates an in-memory browser Blob URL for the provided audio [bytes].
  static String createBlobUrl(List<int> bytes, String mimeType) {
    try {
      final jsArray = Uint8List.fromList(bytes).toJS;
      final blobParts = [jsArray].toJS;
      final options = web.BlobPropertyBag(type: mimeType);
      final blob = web.Blob(blobParts, options);
      return web.URL.createObjectURL(blob);
    } catch (_) {
      return '';
    }
  }
}
