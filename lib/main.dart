import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pwj/bloc/submit_counter_bloc.dart';
import 'package:pwj/bloc/word_holder_bloc.dart';
import 'package:pwj/tflite_models.dart';
import 'agreements.dart';
import 'database_counts.dart';
import 'my_shared_preferences.dart';
import 'mainpage.dart';
import 'welcome.dart';
import 'xml_cache.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown])
      .then((_) {
    runApp(MyApp());
  });
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
    providers: [
          BlocProvider<WordHolderBloc>(create: (context) => WordHolderBloc(Random().nextInt(400) + 1, false, [])),
          BlocProvider<SubmitCounterBloc>(create: (context) => SubmitCounterBloc(0, 0)),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Practice Writing Japanese',
      theme: ThemeData(
          scaffoldBackgroundColor:
          const Color.fromRGBO(18, 18, 18, 1)),
      home: HomeScreen(),
    ));
  }
}

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  bool isNotFirstRun = false;
  Timer? _timer; // Timer object
  int _start = 120; // Start time in seconds (2 minutes)

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
          (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    MySharedPreferences.instance.getBooleanValue("isNotFirstRun").then((value) {
      setState(() {
        isNotFirstRun = value;
      });
    });
    startTimer();
    loadAssets();
  }

  Future<void> loadAssets() async {
    await XMLDataManager().loadXMLData('assets/output.xml');
    await TFLiteModelManager().loadModel();
    await DatabaseManager().database;

    setState(() {
      _start = 0;
      _timer!.cancel();
    });

    // After loading is done, navigate to another screen or change the state
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => isNotFirstRun ? MainPage() : Welcome()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${isNotFirstRun ? 'Loading' : "Downloading"} assets...", style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 30)),
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 30),
                child: Center(
                    child: Text(
                      "We recommend closing all other apps while using this app",
                      style: TextStyle(fontSize:13.0,
                        color: Color.fromRGBO(255, 255, 255, 0.60),
                      ),
                      textAlign: TextAlign.center,
                    )
                )),
            isNotFirstRun ? Container() :
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                  child: Text(
                    "Estimated time remaining: ${_start} second${_start == 1 ? '' : 's'}",
                    style: TextStyle(fontSize:13.0,
                      color: Color.fromRGBO(255, 255, 255, 0.60),
                    ),
                    textAlign: TextAlign.center,
                  )
            )),
            CircularProgressIndicator(),
          ],
        )// Loading indicator
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  // This widget is the root of your application.

  bool isNotFirstRun = false;

  HomeScreenState() {
    MySharedPreferences.instance.getBooleanValue("isNotFirstRun").then((value) {
      setState(() {
        isNotFirstRun = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Practice Writing Japanese',
        theme: ThemeData(
            scaffoldBackgroundColor:
                const Color.fromRGBO(18, 18, 18, 1)), //#121212 white opacity 87, 60, 38 (high, medium, disabled)
        //if true return intro screen for first time Else go to login Screen
        home: isNotFirstRun ? const LoadingScreen() : const Agreements(),
    );
  }
}
