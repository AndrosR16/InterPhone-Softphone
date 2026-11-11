import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyB-TwHMeJbCHk3KCXvFk0lEbhVFnbXWDOA",
            authDomain: "inter-phone-softphone-3in1n8.firebaseapp.com",
            projectId: "inter-phone-softphone-3in1n8",
            storageBucket: "inter-phone-softphone-3in1n8.firebasestorage.app",
            messagingSenderId: "290502027315",
            appId: "1:290502027315:web:1ae5fda84bd2a76f7bdb46"));
  } else {
    await Firebase.initializeApp();
  }
}
