import 'package:firebase_auth/firebase_auth.dart' as fauth;
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class AuthService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  static AuthService? _instance;
  AuthService._();
  factory AuthService() => _instance ??= AuthService._();

  final fauth.FirebaseAuth _auth = fauth.FirebaseAuth.instance;
  DateTime now = DateTime.now();
  DateFormat formatedDate = DateFormat.yMd().add_Hm();

  Stream<fauth.User> authStateChanges() async* {
    _auth.authStateChanges();
  }

  Future<String?> getCurrentUserUid() async {
    final user = _auth.currentUser;
    if (user != null) {
      return user.uid;
    } else {
      return null; // User is not logged in
    }
  }

  Future<String?> registration(
      {required String username,
      required String email,
      required String password}) async {
    try {
      if (username.isNotEmpty) {
        fauth.UserCredential userCredential =
            await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Record registration to Firebase Realtime Database
        await _database.child('karyawan').child(userCredential.user!.uid).set({
          'username': username,
          'email': email,
          'jabatan': 'Kasir',
          'timestamp': formatedDate.format(now),
        });

        return 'Success';
      } else {
        return 'Username is empty. Please fill the username';
      }
    } on fauth.FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        return 'The account already exists for that email.';
      } else {
        return e.message;
      }
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      fauth.UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await _database.child('karyawan').child(userCredential.user!.uid).update({
        'timestamp': formatedDate.format(now),
      });

      return 'Success';
    } on fauth.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        return 'Wrong password provided for that user.';
      } else {
        return e.message;
      }
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error logging out: $e');
    }
  }
}
