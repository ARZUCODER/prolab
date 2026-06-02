import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';
import 'package:prolab/features/user_profile/data/repositories/user_repository.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final UserRepository _userRepository;

  AuthRepository({
    firebase_auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    UserRepository? userRepository,
  })  : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _userRepository = userRepository ?? UserRepository();

  Stream<UserModel> get user {
    return _firebaseAuth.authStateChanges().asyncExpand((firebaseUser) async* {
      if (firebaseUser == null) {
        yield UserModel.empty;
      } else {
        UserModel authUser = UserModel.fromFirebaseAuthUser(firebaseUser);
        try {
          final dbUser = await _userRepository.getUser(firebaseUser.uid);
          if (dbUser != null) {
            authUser = dbUser.mergeWith(authUser);
          } else {
            await _userRepository.createUser(authUser.copyWith(
              isProfileComplete: false,
            ));
            final newUser = await _userRepository.getUser(authUser.id);
            if (newUser != null) {
              authUser = newUser.mergeWith(authUser);
            }
          }
        } catch (_) {}
        yield authUser;
        yield* _userRepository.getUserStream(firebaseUser.uid).map((dbUser) {
          return dbUser?.mergeWith(authUser) ?? authUser;
        });
      }
    });
  }

  Future<void> logInWithGoogle() async {
    try {
      try {
        await _googleSignIn.disconnect();
      } catch (_) {}

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> logOut() async {
    try {
      await _googleSignIn.disconnect();
      await _firebaseAuth.signOut();
    } catch (e) {
      try {
        await _firebaseAuth.signOut();
      } catch (_) {}
    }
  }

  Future<void> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw 'error_user_not_found';

      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      await user.delete();

      await logOut();
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw 'error_requires_recent_login';
      }
      throw e.code;
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    if (email.trim().toLowerCase().endsWith('@prolab.uz')) throw 'error_restricted_email';
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') throw 'error_email_already_in_use';
      if (e.code == 'invalid-email') throw 'error_invalid_email';
      if (e.code == 'weak-password') throw 'error_weak_password';
      throw 'error_generic';
    } catch (e) { throw 'error_generic'; }
  }

  Future<void> logInWithEmailAndPassword({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'error_user_not_found'; // Havfsizlik uchun umumiy xato
      }
      if (e.code == 'invalid-email') throw 'error_invalid_email';
      throw 'error_generic';
    } catch (_) { throw 'error_generic'; }
  }

  Future<void> logInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);
      final appleIdCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: nonce,
      );
      final firebase_auth.OAuthCredential credential = firebase_auth.OAuthProvider('apple.com').credential(
        idToken: appleIdCredential.identityToken,
        accessToken: appleIdCredential.authorizationCode,
        rawNonce: rawNonce,
      );
      await _firebaseAuth.signInWithCredential(credential);
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') throw 'error_user_not_found';
      if (e.code == 'invalid-email') throw 'error_invalid_email';
      throw 'error_generic';
    } catch (_) { throw 'error_generic'; }
  }

  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}