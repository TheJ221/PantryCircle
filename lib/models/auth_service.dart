import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

// GOOGLE SIGN-IN AND SIGN-OUT
// FIREBASE REMEMBERS THE USER ON THE PHONE, SO THEY STAY SIGNED IN.
// ON ANDROID IT USES THE GOOGLE ACCOUNT PICKER; ON THE WEB (kIsWeb)
// IT USES FIREBASE'S OWN GOOGLE POP-UP
class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // THE SIGNED-IN USER, OR NULL WHEN NOBODY IS SIGNED IN
  User? get currentUser => _firebaseAuth.currentUser;

  // GOOGLE SIGN-IN HAS TO BE SET UP ONCE, BEFORE runApp (ANDROID ONLY)
  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }
    await _googleSignIn.initialize();
  }

  // SIGN IN WITH GOOGLE. RETURNS NULL IF THE PERSON CLOSES THE PICKER
  Future<User?> signInWithGoogle() async {
    if (kIsWeb) {
      return _signInOnWeb();
    }
    try {
      // 1 - SHOW THE GOOGLE ACCOUNT PICKER
      final googleAccount = await _googleSignIn.authenticate();

      // 2 - GET THE TOKEN THAT PROVES WHO THEY ARE
      final idToken = googleAccount.authentication.idToken;

      // 3 - USE IT TO SIGN IN TO FIREBASE
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _firebaseAuth.signInWithCredential(credential);
      return result.user;
    } on GoogleSignInException catch (error) {
      // CLOSING THE PICKER IS NOT AN ERROR
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  // THE WEB: A GOOGLE POP-UP WINDOW RUN BY FIREBASE
  Future<User?> _signInOnWeb() async {
    try {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});
      final result = await _firebaseAuth.signInWithPopup(provider);
      return result.user;
    } on FirebaseAuthException catch (error) {
      // CLOSING THE POP-UP IS NOT AN ERROR
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow;
    }
  }

  // SIGN OUT OF BOTH GOOGLE AND FIREBASE
  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _firebaseAuth.signOut();
  }
}
