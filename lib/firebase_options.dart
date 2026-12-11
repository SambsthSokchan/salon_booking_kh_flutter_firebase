import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Placeholder Firebase configuration for SalonBookingKH.
/// Run `flutterfire configure` to overwrite this file with live project keys.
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
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAkfTzCW06Uyx6Jk1sa0lHgxdKJItgYb_4',
    appId: '1:490350757859:web:f8339f10c8f73a848b82d6',
    messagingSenderId: '490350757859',
    projectId: 'salonbookingkh',
    authDomain: 'salonbookingkh.firebaseapp.com',
    storageBucket: 'salonbookingkh.firebasestorage.app',
    measurementId: 'G-FWWDYJQHCX',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'salonbookingkh',
    storageBucket: 'salonbookingkh.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'salonbookingkh',
    iosBundleId: 'com.salonbookingkh.salonBookingKh',
    storageBucket: 'salonbookingkh.appspot.com',
  );
}
