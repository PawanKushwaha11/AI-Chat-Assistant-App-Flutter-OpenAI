import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ai/Bloc/Home_Bloc/home_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'Bloc/auth_Bloc/auth_bloc.dart';
import 'Bloc/auth_Bloc/auth_event.dart';
import 'Ui/Auth/Shaplash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Gemini.reInitialize(apiKey: "AIzaSyC3kInQMMC4MFRZ-UxAXR_0x1IPTiGjx74", enableDebugging: true);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()..add(ShaplasScreenNevigationEvent())),
        BlocProvider(create: (context) => HomeBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shoping app',
        home: ShaplashScreen(),
      ),
    );
  }
}
