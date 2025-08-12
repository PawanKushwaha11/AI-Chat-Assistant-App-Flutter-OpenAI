abstract class AuthState {}

class AuthInitial extends AuthState {}

class GoogleLoginLoadingState extends AuthState {}

class GoogleLoginFilledState extends AuthState {}

class LogindoneNevigationHomepage extends AuthState {}

class ShaplashScreenHomepage extends AuthState {}

class ShaplashScreenLoginScreen extends AuthState {}
