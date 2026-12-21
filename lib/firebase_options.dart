import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for Firebase project `er---pmis`.
class DefaultFirebaseOptions {
  static bool get isConfigured => true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('ER-PMIS does not support web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS is not configured for ER-PMIS.');
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Desktop platforms are not configured for ER-PMIS.',
        );
      default:
        throw UnsupportedError('Unsupported platform: $defaultTargetPlatform');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBwQk4ndi3Dbi1LE8wB5kIumbY86a24w4c',
    appId: '1:139767808493:android:a5688714f64e857ef3a7e4',
    messagingSenderId: '139767808493',
    projectId: 'er---pmis',
    storageBucket: 'er---pmis.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCQ7OwU96BLW4vMFNoxYUI8JsENhwUw-X4',
    appId: '1:139767808493:ios:9062bfadd9a728a6f3a7e4',
    messagingSenderId: '139767808493',
    projectId: 'er---pmis',
    storageBucket: 'er---pmis.firebasestorage.app',
    iosBundleId: 'com.synergiz.erpmismobile',
  );
}
