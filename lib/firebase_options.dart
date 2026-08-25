// File generated for Firebase project kidschores-family-app.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return ios;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCLSyUbA-nHAgJYzEk2MZuTJ-eVnziViKI',
    appId: '1:466752802036:web:d52731f7b48f161beb62a1',
    messagingSenderId: '466752802036',
    projectId: 'kidschores-family-app',
    authDomain: 'kidschores-family-app.firebaseapp.com',
    storageBucket: 'kidschores-family-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAgY2sDOFMXY1on7-VFZwo0i4G31Zl08ZI',
    appId: '1:466752802036:android:d66c26b4c2fb4521eb62a1',
    messagingSenderId: '466752802036',
    projectId: 'kidschores-family-app',
    storageBucket: 'kidschores-family-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBRxLQpON7o191ypbD_M39n3R06NTVgJgs',
    appId: '1:466752802036:ios:5a1b0bca3dfae019eb62a1',
    messagingSenderId: '466752802036',
    projectId: 'kidschores-family-app',
    storageBucket: 'kidschores-family-app.firebasestorage.app',
    iosBundleId: 'com.example.kidsChores',
  );
}
