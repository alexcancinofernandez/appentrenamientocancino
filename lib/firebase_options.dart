import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no está configurado para esta plataforma.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB_Wo1hLayptZgv-66E21GCP7xJjiqOkHk',
    appId: '1:90141256341:android:1f69e18b4d9e36c5d3c99c',
    messagingSenderId: '90141256341',
    projectId: 'appdeentrenamiento-abeff',
    storageBucket: 'appdeentrenamiento-abeff.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB_Wo1hLayptZgv-66E21GCP7xJjiqOkHk',
    appId: '1:90141256341:web:b83c2016abf46806d3c99c',
    messagingSenderId: '90141256341',
    projectId: 'appdeentrenamiento-abeff',
    storageBucket: 'appdeentrenamiento-abeff.firebasestorage.app',
    authDomain: 'appdeentrenamiento-abeff.firebaseapp.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB_Wo1hLayptZgv-66E21GCP7xJjiqOkHk',
    appId: '1:90141256341:ios:36586d972d8c4c1ad3c99c',
    messagingSenderId: '90141256341',
    projectId: 'appdeentrenamiento-abeff',
    storageBucket: 'appdeentrenamiento-abeff.firebasestorage.app',
    iosBundleId: 'com.example.appdeentrenamiento',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB_Wo1hLayptZgv-66E21GCP7xJjiqOkHk',
    appId: '1:90141256341:ios:36586d972d8c4c1ad3c99c',
    messagingSenderId: '90141256341',
    projectId: 'appdeentrenamiento-abeff',
    storageBucket: 'appdeentrenamiento-abeff.firebasestorage.app',
    iosBundleId: 'com.example.appdeentrenamiento',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB_Wo1hLayptZgv-66E21GCP7xJjiqOkHk',
    appId: '1:90141256341:web:83ca6b692bab6704d3c99c',
    messagingSenderId: '90141256341',
    projectId: 'appdeentrenamiento-abeff',
    storageBucket: 'appdeentrenamiento-abeff.firebasestorage.app',
    authDomain: 'appdeentrenamiento-abeff.firebaseapp.com',
  );
}