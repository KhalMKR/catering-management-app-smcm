import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:catering_management_app/services/supabase_service.dart';
import '../models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

ValueNotifier<AuthService> authService = ValueNotifier(AuthService());

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> loginUser({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerUser({
    required String username,
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update display name in Firebase immediately
    await userCredential.user!.updateDisplayName(username);

    try {
      await SupabaseService.client.from('users').insert({
        'user_id': userCredential.user!.uid,
        'full_name': username,
      }).select();
    } catch (e) {
      rethrow;
    }
    return userCredential;
  }

  // Fetch user profile from Supabase
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await SupabaseService.client
          .from('users')
          .select()
          .eq('user_id', userId)
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> logOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> updateUsername({required String username}) async {
    try {
      // 1. Update Firebase Auth (Updates the current session)
      await currentUser!.updateDisplayName(username);
      
      // 2. Update Supabase Database (Updates the text shown on Dashboard)
      await SupabaseService.client
          .from('users')
          .update({'full_name': username})
          .eq('user_id', currentUser!.uid);
          
      // 3. Force refresh the user object locally to reflect changes immediately
      await currentUser!.reload(); 
      
    } catch (e) {
      print("Error updating username: $e");
      rethrow;
    }
  }

  Future<void> deleteUser({
    required String email,
    required String password,
  }) async {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.delete();
    await _auth.signOut();
  }

  Future<void> resetPasswordfromCurrentPassword({
    required String email,
    required String CurrentPassword,
    required String newPassword,
  }) async {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: CurrentPassword,
    );
    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.updatePassword(newPassword);
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      print('Starting Google Sign-In...');
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        print("User canceled Google Sign-In");
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('Signing in to Firebase...');
      final userCredential = await _auth.signInWithCredential(credential);
      print('Firebase sign-in successful: ${userCredential.user?.email}');

      if (userCredential.user != null) {
        try {
          await SupabaseService.client.from('users').insert({
            'user_id': userCredential.user!.uid,
            'full_name': userCredential.user!.displayName ?? 'Google User',
          }).select();
        } catch (e) {
          print('Supabase insert error (might already exist): $e');
        }
      }

      return userCredential;
    } catch (e) {
      print("Google Sign-In Error: $e");
      rethrow; 
    }
  }

  Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final credential = FacebookAuthProvider.credential(
          result.accessToken!.tokenString,
        );
        final userCredential = await _auth.signInWithCredential(credential);

        if (userCredential.user != null) {
          try {
            await SupabaseService.client.from('users').insert({
              'user_id': userCredential.user!.uid,
              'full_name': userCredential.user!.displayName ?? 'Facebook User',
            }).select();
          } catch (e) {
            // User might already exist, ignore
          }
        }

        return userCredential;
      }
      return null;
    } catch (e) {
      print("Facebook Login Error: $e");
      return null;
    }
  }
}