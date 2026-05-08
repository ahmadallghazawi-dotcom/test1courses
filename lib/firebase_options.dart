import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// Default Firebase Options
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      // ✅ Android
      case TargetPlatform.android:
        return android;

      // ✅ iOS
      case TargetPlatform.iOS:
        return ios;

      default:
        throw UnsupportedError('This app supports only Android and iOS.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyChXjy3L_vRNftctZWc1ZgSsShhSsghYdc',
    appId: '1:425429407334:android:ea906efd2606e1ca42bfa7',
    messagingSenderId: '425429407334',
    projectId: 'coursesapp-8e6e9',
    storageBucket: 'coursesapp-8e6e9.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBaaM9TS1GX9jifKW4KCELnnNPpFana6QE',
    appId: '1:425429407334:ios:77a4ba20ff8e20dc42bfa7',
    messagingSenderId: '425429407334',
    projectId: 'coursesapp-8e6e9',
    storageBucket: 'coursesapp-8e6e9.firebasestorage.app',
    iosBundleId: 'com.example.courses',
  );
}
