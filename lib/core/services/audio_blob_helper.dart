import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

class AudioBlobHelper {
  static String createBlobUrl(List<int> bytes, String mimeType) {
    if (kIsWeb) {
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
    return '';
  }
}
