import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAEBmQzd47obyKb6TFtzDBGgm0_8fp4Mqk',
    appId: '1:851466452273:web:2e4191073ba582c1030410',
    messagingSenderId: '851466452273',
    projectId: 'projectrhythm-aba69',
    authDomain: 'projectrhythm-aba69.firebaseapp.com',
    storageBucket: 'projectrhythm-aba69.firebasestorage.app',
    measurementId: 'G-DW0XH20DDD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA94jB-Ork2N2-bcGcHcPtTaVkLtyrEpkc',
    appId: '1:851466452273:android:f19308b537a835ed030410',
    messagingSenderId: '851466452273',
    projectId: 'projectrhythm-aba69',
    storageBucket: 'projectrhythm-aba69.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCBsS9EWnwZF3e2l7RD6JwAd9eoZMIf8Gw',
    appId: '1:851466452273:ios:6ea02a0cf5ea2d94030410',
    messagingSenderId: '851466452273',
    projectId: 'projectrhythm-aba69',
    storageBucket: 'projectrhythm-aba69.firebasestorage.app',
    iosBundleId: 'com.rhythmsheet.rhythmSheet',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCBsS9EWnwZF3e2l7RD6JwAd9eoZMIf8Gw',
    appId: '1:851466452273:ios:6ea02a0cf5ea2d94030410',
    messagingSenderId: '851466452273',
    projectId: 'projectrhythm-aba69',
    storageBucket: 'projectrhythm-aba69.firebasestorage.app',
    iosBundleId: 'com.rhythmsheet.rhythmSheet',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAEBmQzd47obyKb6TFtzDBGgm0_8fp4Mqk',
    appId: '1:851466452273:web:73451ce81cb03430030410',
    messagingSenderId: '851466452273',
    projectId: 'projectrhythm-aba69',
    authDomain: 'projectrhythm-aba69.firebaseapp.com',
    storageBucket: 'projectrhythm-aba69.firebasestorage.app',
    measurementId: 'G-861GVVBWH7',
  );
}
