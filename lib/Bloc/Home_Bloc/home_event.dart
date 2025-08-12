abstract class HomeEvent {}

class UploadImageEvent extends HomeEvent {
  final dynamic imageFile;

  UploadImageEvent(this.imageFile);
}

class RemoveImageEvent extends HomeEvent {}

class getairesEvent extends HomeEvent {
  final String GetUserInputText;

  getairesEvent(this.GetUserInputText);
}
