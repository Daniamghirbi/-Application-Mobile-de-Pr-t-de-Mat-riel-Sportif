import 'package:firebase_core/firebase_core.dart';

/// Public Firebase Web configuration for this Flutter application.
class FirebaseConfig {
  static const _apiKey = 'AIzaSyAt9rJbE4-oLwUtFkdC3uz4Egyg_Fny7tU';
  static const _appId = '1:126777142958:web:78cf490f11d6a4194c473f';
  static const _messagingSenderId = '126777142958';
  static const _projectId = 'pretdematerielsportif';
  static const _authDomain = 'pretdematerielsportif.firebaseapp.com';
  static const _storageBucket = 'pretdematerielsportif.firebasestorage.app';

  static bool get isConfigured =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _messagingSenderId.isNotEmpty &&
      _projectId.isNotEmpty;

  static Future<bool> initialize() async {
    if (!isConfigured) return false;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: _apiKey,
        appId: _appId,
        messagingSenderId: _messagingSenderId,
        projectId: _projectId,
        authDomain: _authDomain.isEmpty ? null : _authDomain,
        storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
      ),
    );
    return true;
  }
}
