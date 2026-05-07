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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC0L-hE2Zz-BPzuCvJoKcmdru815b-JFnI',
    appId: '1:447118241374:android:921358b644542c0ba9cecf',
    messagingSenderId: '447118241374',
    projectId: 'pruebaflutter-71c34',
    storageBucket: 'pruebaflutter-71c34.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCg7P4nILQQs7srtNJVp8YGVBvEc23B0Sc',
    appId: '1:447118241374:web:ea23d2b892781b65a9cecf',
    messagingSenderId: '447118241374',
    projectId: 'pruebaflutter-71c34',
    authDomain: 'pruebaflutter-71c34.firebaseapp.com',
    storageBucket: 'pruebaflutter-71c34.firebasestorage.app',
  );

}