import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<GoogleLoginEvent>(_GoogleLogin);
    on<ShaplasScreenNevigationEvent>(_shaplashScreenNevigation);
  }

  _GoogleLogin(GoogleLoginEvent event, Emitter<AuthState> emit) async {
    GoogleSignIn googleSignIn = GoogleSignIn();
    emit(GoogleLoginLoadingState());
    try {
      await Future.delayed(Duration(seconds: 2));
      var result = await googleSignIn.signIn();
      if (result == null) {
        return;
      }
      final userdata = await result.authentication;
      final credential = await GoogleAuthProvider.credential(
        idToken: userdata.idToken,
        accessToken: userdata.accessToken,
      );
      final finalresult = await FirebaseAuth.instance.signInWithCredential(credential);
      print(result.email);
      print(result.photoUrl);
      print(result.displayName);
      print(result.id);

      final SharedPreferences LocalDatabase = await SharedPreferences.getInstance();

      await LocalDatabase.setString("id", result.id);

      await LocalDatabase.setString("email", result.email);
      await LocalDatabase.setString("name", result.displayName!);
      await LocalDatabase.setString("profileimage", result.photoUrl!);
      final messagesRef = FirebaseFirestore.instance
          .collection("all_user_chat")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection("message");

      final snapshot = await messagesRef.get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      emit(LogindoneNevigationHomepage());
    } catch (e) {
      print("error$e");
      emit(GoogleLoginFilledState());
    }
  }

  _shaplashScreenNevigation(ShaplasScreenNevigationEvent event, Emitter<AuthState> emit) async {
    await Future.delayed(Duration(seconds: 3));
    final SharedPreferences LocalDatabase = await SharedPreferences.getInstance();
    var action = LocalDatabase.getString('id');
    if (action == null) {
      emit(ShaplashScreenLoginScreen());
    } else {
      final messagesRef = FirebaseFirestore.instance
          .collection("all_user_chat")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection("message");

      final snapshot = await messagesRef.get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      Future.delayed(Duration(seconds: 2));
      emit(ShaplashScreenHomepage());
    }
  }
}
