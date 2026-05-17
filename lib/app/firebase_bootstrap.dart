import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

/// Hot restart sonrası [duplicate-app] hatasını önleyerek Firebase'i başlatır.
Future<void> ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
}
