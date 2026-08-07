import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD6waQREYXxrjv9w85y07i-DD8b530lHxA',
    appId: '1:102128889884:web:6aec2284d9b96db3b3afd9',
    messagingSenderId: '102128889884',
    projectId: 'docdash-93554',
    authDomain: 'docdash-93554.firebaseapp.com',
    storageBucket: 'docdash-93554.firebasestorage.app',
    measurementId: 'G-DP8NHD0WCZ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDBB5ayy4y83wuLNchMB2ynlnrdRthTivU',
    appId: '1:102128889884:android:4cb925f2f7e34b53b3afd9',
    messagingSenderId: '102128889884',
    projectId: 'docdash-93554',
    storageBucket: 'docdash-93554.firebasestorage.app',
  );
}
