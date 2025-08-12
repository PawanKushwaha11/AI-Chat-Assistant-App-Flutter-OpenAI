import 'package:flutter/material.dart';
import 'package:flutter_ai/Res/Colour.dart';
import 'package:flutter_ai/Ui/Auth/Login_Screen.dart';
import 'package:flutter_ai/Ui/HomePage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Bloc/auth_Bloc/auth_bloc.dart';
import '../../Bloc/auth_Bloc/auth_state.dart';

class ShaplashScreen extends StatelessWidget {
  const ShaplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColour.appcolor,
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) async {
            if (state is ShaplashScreenLoginScreen) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Homepage()),
              );
            }
          },
          child: Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(child: SpinKitRotatingCircle(color: Colors.white, size: 50.0)),
                ),

                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 35),
                    child: Text(
                      "By pawan",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontWeight: FontWeight.bold,
                        color: AppColour.appSearchboxfontcolor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
