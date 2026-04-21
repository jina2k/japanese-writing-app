import 'package:flutter/material.dart';
import 'my_shared_preferences.dart';
import 'mainpage.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Center(
                child: Text(
                  "Welcome!",
                  style: TextStyle(fontSize:40.0,
                      color: Color.fromRGBO(255, 255, 255, 0.87),
                      fontWeight: FontWeight.w600
                  ),
                  textAlign: TextAlign.center,
                )
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                child: Center(
                  child: Text(
                    "This app's purpose is mainly to help you practice writing and reading hiragana and katakana.",
                    style: TextStyle(fontSize:25.0,
                        color: Color.fromRGBO(255, 255, 255, 0.60),
                    ),
                    textAlign: TextAlign.center,
                  )
              )),
              SizedBox(
                width: 150,
                child: FilledButton(
                  style: const ButtonStyle(
                    backgroundColor: MaterialStatePropertyAll(Colors.blue),
                  ),
                  onPressed: () => {
                    Navigator.of(context).push(_createRoute(true))
                  },
                  child: const Text(
                    "Continue",
                    style: TextStyle(fontSize:16.0,
                        color: Color.fromRGBO(255, 255, 255, 0.87),
                    ),
                  )
                )
              )
            ]

        ),
      ),

    );
  }
}

Route _createRoute(bool check) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => check ? const Welcome2() : const MainPage(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

class Welcome2 extends StatelessWidget {
  const Welcome2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Center(
                  child: Text(
                    "Disclaimer",
                    style: TextStyle(fontSize:40.0,
                        color: Color.fromRGBO(255, 255, 255, 0.87),
                        fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  )
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  child: Center(
                      child: Text(
                        "Pre-existing knowledge on hiragana and katakana alphabets is recommended.\n"
                        "We also provide tools that teach you how to write each character.",
                        style: TextStyle(fontSize:25.0,
                            color: Color.fromRGBO(255, 255, 255, 0.60),
                        ),
                        textAlign: TextAlign.center,
                      )
                  )),
              SizedBox(
                  width: 150,
                  child: FilledButton(
                      style: const ButtonStyle(
                        backgroundColor: MaterialStatePropertyAll(Colors.blue),
                      ),
                      onPressed: () => {
                        Navigator.of(context).push(_createRoute(false)),
                        MySharedPreferences.instance.setBooleanValue('isNotFirstRun', true)
                      },
                      child: const Text(
                        "Continue",
                        style: TextStyle(fontSize:16.0,
                            color: Color.fromRGBO(255, 255, 255, 0.87),
                        ),
                      )
                  )
              )
            ]

        ),
      ),

    );
  }
}