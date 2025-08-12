import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ai/Res/Colour.dart';
import 'package:flutter_ai/Ui/HomePage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../Bloc/auth_Bloc/auth_bloc.dart';
import '../../Bloc/auth_Bloc/auth_event.dart';
import '../../Bloc/auth_Bloc/auth_state.dart';
import '../widget/App_Size_box.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    var bloc = BlocProvider.of<AuthBloc>(context);
    return SafeArea(
      child: WillPopScope(
        onWillPop: () async {
          SystemNavigator.pop();
          return false;
        },
        child: Scaffold(
          backgroundColor: AppColour.appcolor,
          body: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is GoogleLoginFilledState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    elevation: 2,
                    backgroundColor: AppColour.appcolor,
                    content: Text(
                      "Login Filled Plese Restart The App",
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColour.white),
                    ),
                  ),
                );
              } else if (state is LogindoneNevigationHomepage) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Homepage()),
                );
                print("Nevigate on homepage");
              }
            },
            builder: (context, state) {
              return Container(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Text(
                        "Deep Chat",
                        style: TextStyle(
                          fontFamily: "Delius",
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                          fontSize: 25,
                          color: AppColour.appSearchboxfontcolor,
                        ),
                      ),
                    ),

                    AppSizeBox(height: height * .2, width: 00),
                    Center(child: SpinKitWave(color: Colors.white.withOpacity(0.4), size: 50.0)),
                    Spacer(),
                    Container(
                      height: height * .38,
                      decoration: BoxDecoration(
                        color: AppColour.black.withOpacity(0.6),

                        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      child: Center(
                        child: GestureDetector(
                          onTap: () {
                            bloc.add(GoogleLoginEvent());
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 30, right: 30),
                            child: Container(
                              height: height * .07,
                              decoration: BoxDecoration(
                                color: AppColour.appcolor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: state is GoogleLoginLoadingState
                                  ? Center(
                                      child: SizedBox(
                                        width: width * .0430,
                                        height: height * .02,
                                        child: CircularProgressIndicator(
                                          color: AppColour.appSearchboxfontcolor,
                                        ),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          "assets/images/google_img.jpg",
                                          height: height * .06,
                                          width: width * .1,
                                          fit: BoxFit.cover,
                                        ),
                                        AppSizeBox(height: 00, width: width * .02),
                                        Text(
                                          "Sign In With Google",
                                          style: TextStyle(
                                            fontFamily: "Poppins",
                                            fontSize: 13,
                                            color: AppColour.appSearchboxfontcolor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
