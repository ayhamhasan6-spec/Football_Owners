import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    // Fallbacks so mobile still works
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  // ── WEB (from Firebase Console) ─────────────────────────────────────────
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY', // ← from console
    authDomain: 'YOUR_PROJECT.firebaseapp.com', // ← from console
    projectId: 'YOUR_PROJECT_ID', // ← from console
    storageBucket: 'YOUR_PROJECT.appspot.com', // ← from console
    messagingSenderId: '123456789', // ← from console
    appId: '1:123456789:web:xxxxxxxxxxxx', // ← from console
    measurementId: 'G-XXXXXXXXXX', // ← optional
  );

  // ── Mobile placeholders (keep your existing configs) ────────────────────
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:123456789:android:xxxxxxxx',
    messagingSenderId: '123456789',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:123456789:ios:xxxxxxxx',
    messagingSenderId: '123456789',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT.appspot.com',
    iosBundleId: 'com.example.app',
  );
}
