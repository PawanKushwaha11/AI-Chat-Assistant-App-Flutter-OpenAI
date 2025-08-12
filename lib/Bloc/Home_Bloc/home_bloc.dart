import 'dart:async';

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

import 'package:speech_to_text/speech_to_text.dart';

import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  Uint8List? uintimg;

  HomeBloc() : super(HomeInitial()) {
    on<UploadImageEvent>(_Uploadingimg);
    on<RemoveImageEvent>(_Removeimage);

    on<getairesEvent>(_GetAiRes);
  }

  _Uploadingimg(UploadImageEvent event, Emitter<HomeState> emit) async {
    try {
      emit(UploadSuccess(event.imageFile));
      uintimg = await event.imageFile.readAsBytes();
    } catch (e) {
      emit(UploadFailure());
    }
  }

  _GetAiRes(getairesEvent event, Emitter<HomeState> emit) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final newChatRef = FirebaseFirestore.instance
          .collection('all_user_chat')
          .doc(uid)
          .collection("message");

      await newChatRef.add({
        'sender': 'user',
        'usertext': event.GetUserInputText,
        'timestamp': FieldValue.serverTimestamp(),
      });

      emit(AiTypingState(true));

      var allvaluedata = '';

      final completer = Completer<void>();

      final subscription = Gemini.instance
          .streamGenerateContent(
            event.GetUserInputText,
            images: uintimg != null ? [uintimg!] : [],
            modelName: "models/gemini-1.5-flash",
          )
          .listen(
            (value) {
              allvaluedata += value.output ?? "";
            },
            onDone: () {
              if (!completer.isCompleted) {
                completer.complete();
              }
            },
            onError: (e) {
              completer.complete();
            },
          );

      await completer.future;

      emit(AiTypingState(false));

      if (allvaluedata.trim().isNotEmpty) {
        await newChatRef.add({
          'sender': 'ai',
          'aitext': allvaluedata,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      emit(AiTypingState(false));
    }
  }

  _Removeimage(RemoveImageEvent event, Emitter<HomeState> emit) {
    emit(Removeimg());
  }
}
