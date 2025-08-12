import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ai/Bloc/Home_Bloc/home_bloc.dart';
import 'package:flutter_ai/Bloc/Home_Bloc/home_state.dart';
import 'package:flutter_ai/Res/Colour.dart';
import 'package:flutter_ai/Ui/widget/App_Size_box.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';

import '../Bloc/Home_Bloc/home_event.dart';

class Homepage extends StatelessWidget {
  const Homepage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    int _lastMessageCount = 0;
    bool islod = false;

    final ScrollController _scrollController = ScrollController();
    scrollToBottom() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: Duration(seconds: 1),
            curve: Curves.easeOut,
          );
        }
      });
    }

    var bloc = BlocProvider.of<HomeBloc>(context);
    TextEditingController mysearchController = TextEditingController();
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColour.appcolor,
        appBar: AppBar(
          // toolbarHeight: size.height * .08,
          elevation: 2,
          backgroundColor: AppColour.appcolor,
          centerTitle: true,
          // leading: Icon(Icons.dehaze_rounded, size: 25, color: AppColour.appSearchboxfontcolor),
          title: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "Deep ChatX",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: BlocConsumer<HomeBloc, HomeState>(
          listener: (context, state) {
            if (state is worngreq) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  elevation: 2,
                  backgroundColor: AppColour.appcolor,
                  content: Text(
                    "Server Busy Plese Try Again Some Hours Later ",
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColour.white),
                  ),
                ),
              );
            }

            if (state is GeminiRateLimitState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  elevation: 2,
                  backgroundColor: AppColour.appcolor,
                  content: Text(
                    "Server Busy Plese Try Again Some Hours Later ",
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColour.white),
                  ),
                ),
              );
            }

            if (state is SpeechResultState) {
              mysearchController.text = state.text;
            }
          },

          builder: (context, state) {
            File? imageFile;
            if (state is UploadSuccess) {
              imageFile = state.imageFile;
              print("Your Path $imageFile");
            }
            if (state is AiTypingState) {
              islod = state.response;
            }
            return Column(
              children: [
                Expanded(
                  child: StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection('all_user_chat')
                        .doc(FirebaseAuth.instance.currentUser!.uid)
                        .collection("message")
                        .orderBy("timestamp", descending: false)
                        .snapshots(),
                    builder: (context, AsyncSnapshot snapshot) {
                      final messages = snapshot.data?.docs ?? [];

                      if (messages.length > _lastMessageCount) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          scrollToBottom();
                        });
                      }

                      _lastMessageCount = messages.length;

                      if (snapshot.connectionState == ConnectionState.none) {
                        return Center(
                          child: Text(
                            "Server Busy",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColour.white,
                              fontFamily: "Inter",
                            ),
                          ),
                        );
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Text(
                            "How can I help you today ?",
                            style: TextStyle(
                              fontSize: 19,
                              color: AppColour.white,
                              fontFamily: "Nunito",
                            ),
                          ),
                        );
                      }

                      return RawScrollbar(
                        controller: _scrollController,
                        thumbVisibility: false,

                        thickness: 4,
                        radius: Radius.circular(10),
                        fadeDuration: Duration(seconds: 2),
                        timeToFade: Duration(seconds: 1),
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: BouncingScrollPhysics(),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            var chatdata = snapshot.data!.docs[index];
                            var data = chatdata.data() as Map<String, dynamic>;

                            final userText = data.containsKey('usertext') ? data['usertext'] : '';
                            final aiText = data.containsKey('aitext') ? data['aitext'] : '';

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (userText.toString().trim().isNotEmpty)
                                  Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(left: 25, bottom: 10, top: 10),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: AppColour.grey.withOpacity(0.4),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: Center(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 12,
                                                top: 9,
                                                bottom: 9,
                                                right: 12,
                                              ),
                                              child: Text(
                                                userText,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontFamily: "Inter",
                                                  color: AppColour.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (aiText.toString().trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 10,
                                      bottom: 10,
                                      right: 5,
                                      top: 10,
                                    ),
                                    child: Markdown(
                                      shrinkWrap: true,
                                      styleSheet: MarkdownStyleSheet(
                                        listBullet: TextStyle(color: AppColour.white),
                                        blockSpacing: 10,
                                        pPadding: EdgeInsets.zero,

                                        p: TextStyle(
                                          fontFamily: "Inter",
                                          fontSize: 15,
                                          color: AppColour.white,
                                        ),
                                      ),
                                      physics: NeverScrollableScrollPhysics(),
                                      data: aiText,
                                    ),
                                  ),
                                if (index == snapshot.data!.docs.length - 1)
                                  islod == true
                                      ? Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 5,
                                                left: 30,
                                                bottom: 200,
                                              ),
                                              child: SpinKitRotatingCircle(
                                                color: Colors.white,
                                                size: 20.0,
                                              ),
                                            ),
                                          ],
                                        )
                                      : Container(),
                              ],
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColour.appSearchboxcolor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          imageFile != null
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10, left: 10),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.file(
                                          imageFile,
                                          width: size.width * .3,
                                          height: size.height * .150,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 75, top: 5),
                                        child: GestureDetector(
                                          onTap: () {
                                            bloc.add(RemoveImageEvent());
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: AppColour.black,
                                              borderRadius: BorderRadius.circular(100),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(2.0),
                                              child: Center(
                                                child: Icon(
                                                  Icons.clear,
                                                  color: AppColour.white,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Container(),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20),
                        child: TextFormField(
                          cursorColor: AppColour.white,
                          onTap: scrollToBottom(),
                          controller: mysearchController,
                          maxLines: 5,
                          minLines: 1,
                          autofocus: false,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 16,
                            color: AppColour.appSearchboxfontcolor,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: "Ask anything",
                            hintStyle: TextStyle(
                              fontFamily: "Inter",
                              color: AppColour.appSearchboxfontcolor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3, left: 7),
                            child: PopupMenuButton(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              color: AppColour.appSearchboxcolor,

                              icon: Icon(Icons.image, color: AppColour.appSearchboxfontcolor),
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  onTap: () async {
                                    final ImagePicker picker = ImagePicker();
                                    final XFile? pickedFile = await picker.pickImage(
                                      source: ImageSource.gallery,
                                    );

                                    if (pickedFile != null) {
                                      final File imageFile = File(pickedFile.path);

                                      bloc.add(UploadImageEvent(imageFile));
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.image, color: AppColour.appSearchboxfontcolor),
                                        AppSizeBox(height: 00, width: size.width * .03),
                                        Text(
                                          "Photos",
                                          style: TextStyle(
                                            fontFamily: "Nunito",
                                            shadows: [
                                              Shadow(
                                                blurRadius: 4,
                                                color: AppColour.black.withOpacity(0.5),
                                                offset: Offset(1, 1),
                                              ),
                                            ],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppColour.appSearchboxfontcolor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                PopupMenuItem(
                                  onTap: () async {
                                    final ImagePicker picker = ImagePicker();
                                    final XFile? pickedFile = await picker.pickImage(
                                      source: ImageSource.camera,
                                    );

                                    if (pickedFile != null) {
                                      final File imageFile = File(pickedFile.path);

                                      bloc.add(UploadImageEvent(imageFile));
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.photo_camera,
                                          color: AppColour.appSearchboxfontcolor,
                                        ),
                                        AppSizeBox(height: 00, width: size.width * .03),
                                        Text(
                                          "Camera",
                                          style: TextStyle(
                                            fontFamily: "Nunito",
                                            shadows: [
                                              Shadow(
                                                blurRadius: 4,
                                                color: AppColour.black.withOpacity(0.5),
                                                offset: Offset(1, 1),
                                              ),
                                            ],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppColour.appSearchboxfontcolor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: Container()),

                          Padding(
                            padding: const EdgeInsets.only(bottom: 3, right: 20),
                            child: GestureDetector(
                              onTap: () {
                                if (islod != true) {
                                  var check = mysearchController.text.isNotEmpty;
                                  if (check) {
                                    bloc.add(getairesEvent(mysearchController.text.trim()));
                                    bloc.add(RemoveImageEvent());
                                    mysearchController.text = "";

                                    Future.delayed(Duration(milliseconds: 200), () {
                                      scrollToBottom();
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        elevation: 2,
                                        backgroundColor: AppColour.appcolor,
                                        content: Text(
                                          "Plese ask me",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColour.white,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  Future.delayed(Duration(seconds: 1));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      elevation: 2,
                                      backgroundColor: AppColour.appcolor,
                                      content: Text(
                                        "Plese wait For response",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColour.white,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Icon(
                                islod == true
                                    ? CupertinoIcons.app
                                    : CupertinoIcons.chart_bar_alt_fill,
                                color: AppColour.white,
                                size: 26,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
