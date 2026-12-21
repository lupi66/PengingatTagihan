// File ini AKAN DITIMPA otomatis jika menjalankan `flutterfire configure`
// (cara yang disarankan, lihat README). Alternatifnya, isi nilai di bawah
// secara manual dari Firebase Console → Project settings → Your apps → Android.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform => android;

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA3_7GQ58dEVfF2KqyDcHtjiBKXEOdm06w',
    appId: '1:906354523986:android:742504fe45acabc307448b',
    messagingSenderId: '906354523986',
    projectId: 'moneymate-10dc1',
    storageBucket: 'moneymate-10dc1.firebasestorage.app',
  );
}
