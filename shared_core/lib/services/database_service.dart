import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BaseService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Giriş Yapma Fonksiyonu
  Future<UserCredential?> login(String email, String password) async {
    return await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Web'den Ayar Değiştirme (Örn: Uygulama Başlığını Değiştirme)
  Future<void> updateAppSettings(String newTitle) async {
    await firestore.collection('settings').doc('app_config').set({
      'app_title': newTitle,
      'last_update': DateTime.now().toIso8601String(),
    });
  }

  // Mobilin Dinleyeceği Veri Akışı (Stream)
  Stream<DocumentSnapshot> getAppSettings() {
    return firestore.collection('settings').doc('app_config').snapshots();
  }
}