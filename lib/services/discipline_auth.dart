import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class DisciplineAuthError implements Exception {
  const DisciplineAuthError(this.message);
  final String message;
}

class DisciplineAuth {
  DisciplineAuth._();

  static final Map<String, String> _roles = {
    'admin': 'Admin',
    'guru': 'Guru',
    'siswa': 'Siswa',
    'orangtua': 'Orang Tua',
  };
  static Future<void>? _googleInit;
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static Future<void> logout() => _clearSession();

  static Future<void> _clearSession() async {
    await _auth.signOut();
    if (!kIsWeb && _googleInit != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Firebase session has already been closed.
      }
    }
  }

  static Future<({String name, String role})> _approvedProfile(
    User? user,
  ) async {
    if (user == null) {
      throw const DisciplineAuthError('Login gagal. Silakan coba lagi.');
    }
    if (!user.emailVerified) {
      try {
        await user.sendEmailVerification();
      } on FirebaseAuthException catch (e) {
        if (e.code != 'too-many-requests') rethrow;
      }
      throw const DisciplineAuthError(
        'Email belum terverifikasi. Periksa kotak masuk atau spam, lalu masuk kembali.',
      );
    }
    // Refresh the token so Firestore rules see the verified email claim.
    await user.getIdToken(true);
    final db = FirebaseFirestore.instance;
    final ref = db.collection('users').doc(user.uid);
    final data = await db.runTransaction<Map<String, dynamic>?>((transaction) async {
      final doc = await transaction.get(ref);
      if (doc.exists) return doc.data();
      final email = user.email;
      if (email == null || email.isEmpty) {
        throw const DisciplineAuthError('Email akun tidak tersedia.');
      }
      final displayName = user.displayName?.trim() ?? '';
      final rawName = displayName.isEmpty ? email.split('@').first : displayName;
      final name = String.fromCharCodes(rawName.runes.take(120));
      transaction.set(ref, {
        'name': name.isEmpty ? 'Pengguna baru' : name,
        'email': email,
        'role': 'pending',
        'isActive': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    });
    if (data == null || data['role'] == 'pending') {
      throw const DisciplineAuthError(
        'Permohonan akun sudah tercatat. Tunggu persetujuan dan penentuan role oleh admin sekolah.',
      );
    }
    final role = _roles[data['role']];
    final name = data['name'];
    if (data['isActive'] != true || role == null || name is! String || name.trim().isEmpty) {
      throw const DisciplineAuthError('Akun belum aktif atau profil tidak valid. Hubungi admin.');
    }
    return (name: name, role: role);
  }

  static Future<({String name, String role})> loginEmail(
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password,
      );
      return await _approvedProfile(result.user);
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  static Future<({String name, String role})> loginGoogle() async {
    try {
      final UserCredential result;
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});
        result = await _auth.signInWithPopup(provider);
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        await (_googleInit ??= GoogleSignIn.instance.initialize());
        final account = await GoogleSignIn.instance.authenticate();
        final token = account.authentication.idToken;
        if (token == null) {
          throw const DisciplineAuthError('Google ID token tidak tersedia. Periksa konfigurasi Android.');
        }
        result = await _auth.signInWithCredential(
          GoogleAuthProvider.credential(idToken: token),
        );
      } else {
        throw const DisciplineAuthError('Login Google tersedia untuk Android dan Web.');
      }
      return await _approvedProfile(result.user);
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  static Future<void> register(String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password,
    );
    try {
      final user = result.user;
      if (user == null) throw const DisciplineAuthError('Pendaftaran gagal.');
      await user.updateDisplayName(name.trim());
      await user.sendEmailVerification();
      // The first verified login creates an inactive pending profile.
    } finally {
      await _clearSession();
    }
  }

  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // Use the same response for registered and unregistered addresses.
      if (e.code != 'user-not-found') rethrow;
    }
  }

  static String message(Object error) {
    if (error is DisciplineAuthError) return error.message;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'Format email tidak valid.',
        'invalid-credential' || 'wrong-password' || 'user-not-found' => 'Email atau password salah.',
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk atau reset password.',
        'weak-password' => 'Password terlalu lemah.',
        'user-disabled' => 'Akun dinonaktifkan.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'network-request-failed' => 'Periksa koneksi internet.',
        'popup-closed-by-user' || 'cancelled-popup-request' => 'Login Google dibatalkan.',
        'unauthorized-domain' => 'Domain web belum diizinkan di Firebase Authentication.',
        'account-exists-with-different-credential' => 'Email sudah terdaftar dengan metode login lain.',
        _ => 'Autentikasi gagal (${error.code}).',
      };
    }
    if (error is GoogleSignInException) {
      return 'Login Google tidak selesai (${error.code.name}).';
    }
    if (error is FirebaseException) {
      return 'Database tidak dapat diakses (${error.code}).';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
