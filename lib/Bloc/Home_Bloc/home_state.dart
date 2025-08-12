abstract class HomeState {}

class HomeInitial extends HomeState {}

class UploadSuccess extends HomeState {
  final dynamic imageFile;
  UploadSuccess(this.imageFile);
}

class UploadFailure extends HomeState {}

class GeminiRateLimitState extends HomeState {}

class Removeimg extends HomeState {}

class AiTypingState extends HomeState {
  final bool response;
  AiTypingState(this.response);
}

class worngreq extends HomeState {}

class SpeechResultState extends HomeState {
  final String text;
  SpeechResultState(this.text);
}
