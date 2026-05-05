import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  AuthService() {
    _auth.authStateChanges().listen((user) {
      _isLoggedIn = user != null;
      notifyListeners();
    });
  }

  Future<String?> loginAdmin(String email, String password) async {
    try {
      // 1. Intenta autenticar con Firebase Auth
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // 2. Busca el documento en Firestore por UID
      final doc = await _db
          .collection('administradores')
          .doc(cred.user!.uid)
          .get();

      // 3. Verifica que existe y tiene rol admin
      if (!doc.exists) {
        await _auth.signOut();
        return 'UID: ${cred.user!.uid}\nEste usuario no está en la colección administradores.';
      }

      if (doc.data()?['rol'] != 'admin') {
        await _auth.signOut();
        return 'El usuario existe pero no tiene rol de administrador.';
      }

      // 4. Login exitoso
      return null;

    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No existe una cuenta con ese email.';
        case 'wrong-password':
          return 'Contraseña incorrecta.';
        case 'invalid-email':
          return 'El formato del email no es válido.';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada.';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera un momento.';
        case 'network-request-failed':
          return 'Error de red. Verifica tu conexión a internet.';
        case 'invalid-credential':
          return 'Email o contraseña incorrectos.';
        default:
          return 'Error (${e.code}): ${e.message}';
      }
    } catch (e) {
      return 'Error inesperado: ${e.toString()}';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}