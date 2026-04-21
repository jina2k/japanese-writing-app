import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pwj/multiplechoice_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'bloc/word_holder_bloc.dart';
import 'database_counts.dart';
import 'my_shared_preferences.dart';
import 'draw_screen.dart';
import 'new_word.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wordIndex = context.read<WordHolderBloc>().state.cachedWordIndex;
    DatabaseManager dbManager = DatabaseManager();
    double screenRatio = MediaQuery.of(context).size.height / MediaQuery.of(context).size.width;
    // if screenRatio > 1.5,
    // if screenRatio >= 2.0

    bool reallyBigScreen = screenRatio >= 2.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Practice Writing Japanese', style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87))),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(0, 0, 0, 1),
        actions: <Widget>[
          IconButton(
            icon: const Icon(
              Icons.settings,
              color: Color.fromRGBO(255, 255, 255, 0.87),
            ),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SettingsPage()));
            },
          )
        ],
      ),
      body: Stack(
        children: <Widget>[
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Depending on button clicked, pass in hira/kata
            Container(
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                  onPressed: () {
                    int coinflip = Random().nextInt(2);
                    if (coinflip == 0) {
                      Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const DrawScreen(type: 'Hiragana', notList: true)));
                    }
                    else {
                      Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const MultipleChoiceScreen(type: 'Hiragana', notList: true)));
                    }
                  },
                  child: const Text('あ Hiragana Practice',
                      style: TextStyle(fontSize: 16, color: Color.fromRGBO(255, 255, 255, 0.87))),
                )),
            Container(
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                width: double.infinity,
                height: 50,
                child: FilledButton(
                    style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                    onPressed: () {
                      int coinflip = Random().nextInt(2);
                      if (coinflip == 0) {
                        Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const DrawScreen(type: 'Katakana', notList: true)));
                      }
                      else {
                        Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const MultipleChoiceScreen(type: 'Katakana', notList: true)));
                      }
                    },
                    child: const Text('ア Katakana Practice',
                        style: TextStyle(fontSize: 16, color: Color.fromRGBO(255, 255, 255, 0.87))))),
            Container(
              alignment: Alignment.center,
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                width: double.infinity,
                height: 50,
                child: Text('Word Database coming soon!', style: TextStyle(fontSize: 16, color: Color.fromRGBO(255, 255, 255, 0.87)))
            ),
                /*
                child: FilledButton(
                    style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                    onPressed: () => {},
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      //Icon(Icons.lock),
                      Text('Word Database (Coming Soon)', style: TextStyle(fontSize: 16, color: Color.fromRGBO(255, 255, 255, 0.87))),
                    ])
                    // show lock icon if user doesnt have single app purchase
                    )),

                 */
          ]),
          //Color.fromRGBO(203,204,255,1) //cbccff
          //Color.fromRGBO(146,150,240,1) //9296F0
          //Color.fromRGBO(91,99,183,1) //5b63b7
          Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                  height: 50,
                  child: FilledButton(
                      style: const ButtonStyle(
                        backgroundColor: MaterialStatePropertyAll(Colors.blue), //5b63b7
                      ),
                      onPressed: () async {
                        int count = await dbManager.getCount(wordIndex);
                        //check if index in db = 0, meaning first time seeing
                        if (count == 0) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => NewWord()),
                          );
                        }
                        else {
                          bool multiple = BlocProvider.of<WordHolderBloc>(context, listen: false).state.multipleChoice;

                          if (multiple) {
                            //Pass in word param so its not distinguished as hira/kata
                            Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => const MultipleChoiceScreen(type: 'Word', notList: true)));
                          }
                          else {
                            Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => const DrawScreen(type: 'Word', notList: true)));
                          }
                        }
                      },
                      child: const Text("Random Word of the Day",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                          ))))),
        ],
      ),
    );
  }
}

Future<void> _launchUrl(String url) async {
  final Uri _url = Uri.parse(url);
  if (!await launchUrl(_url)) {
    throw Exception('Could not launch $_url');
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isProprietaryAI = false;
  bool isKatakana = false;

  _SettingsPageState() {
    MySharedPreferences.instance.getBooleanValue("proprietaryAI").then((value) => setState(() {
          isProprietaryAI = value;
        }));
    MySharedPreferences.instance.getBooleanValue("katakana").then((value) => setState(() {
          isKatakana = value;
        }));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: const BackButton(color: Color.fromRGBO(255, 255, 255, 0.87)),
          title: const Text('Practice Writing Japanese', style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87))),
          centerTitle: true,
          backgroundColor: Colors.black,
        ),
        body: SingleChildScrollView(
            child: Container(
                margin: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        'There are two options for the AI, Google\'s handwriting (ML Kit) AI and the proprietary AI built off the ETLCDB.',
                        style: TextStyle(
                            fontSize: 20.0, color: Color.fromRGBO(255, 255, 255, 0.60), fontWeight: FontWeight.w500)),
                    CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.blue,
                        title: Text('Use Google\'s AI',
                            style: TextStyle(
                                fontSize: 20.0,
                                color: Color.fromRGBO(255, 255, 255, 0.60),
                                fontWeight: FontWeight.w500)),
                        value: isProprietaryAI,
                        onChanged: (bool? value) {
                          setState(() {
                            MySharedPreferences.instance.setBooleanValue("proprietaryAI", value ?? false);
                            isProprietaryAI = value ?? false;
                          });
                        }),
                    Text('Word practice is defaulted to hiragana, but can be set to katakana below:',
                        style: TextStyle(
                            fontSize: 20.0, color: Color.fromRGBO(255, 255, 255, 0.60), fontWeight: FontWeight.w500)),
                    CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.blue,
                        title: Text('Use Katakana',
                            style: TextStyle(
                                fontSize: 20.0,
                                color: Color.fromRGBO(255, 255, 255, 0.60),
                                fontWeight: FontWeight.w500)),
                        value: isKatakana,
                        onChanged: (bool? value) {
                          setState(() {
                            MySharedPreferences.instance.setBooleanValue("katakana", value ?? false);
                            isKatakana = value ?? false;
                          });
                        }),
                    Text(
                        'This app was made using Flutter, Android Studio and Python.\n'
                        'The AI that handles character recognition was built on top of Japan\'s AIST ETL Character database:',
                        style: TextStyle(
                            fontSize: 20.0, color: Color.fromRGBO(255, 255, 255, 0.60), fontWeight: FontWeight.w500)),
                    Align(
                        alignment: Alignment.center,
                        child: ElevatedButton(
                            onPressed: () {_launchUrl("http://etlcdb.db.aist.go.jp/");},
                            style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                            child: Text(
                              'http://etlcdb.db.aist.go.jp/',
                              style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87)),
                            ))),
                    Column(children: [
                      Text(
                          'where the data was given with permission for fair use.\n'
                          'The list of 800 words (limited to 100 words until word database is implemented) were compiled based on frequently used words, containing only hiragana/kanji characters.\n'
                          'The definitions were based off:\n'
                          'EDICT Japanese-English Electronic Dictionary File by the Electronic Dictionary Research and Development Group, licensed under CC BY-SA 3.0.\n',
                          style: TextStyle(
                            fontSize: 20.0,
                            color: Color.fromRGBO(255, 255, 255, 0.60),
                            fontWeight: FontWeight.w500,
                          )),
                      Text(
                        'Contact: vocabjourneyllc@gmail.com',
                        style: TextStyle(
                          fontSize: 20.0,
                          color: Color.fromRGBO(255, 255, 255, 0.87),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Align(
                          alignment: Alignment.topLeft,
                          child: ElevatedButton(
                              onPressed: () {_launchUrl("https://vocab-journey.pages.dev/termsconditions");},
                              style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                              child: Text(
                                'Terms and Conditions',
                                style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87)),
                              ))),
                      Align(
                          alignment: Alignment.topLeft,
                          child: ElevatedButton(
                              onPressed: () {_launchUrl("https://vocab-journey.pages.dev/privacypolicy");},
                              style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                              child: Text(
                                'Privacy Policy',
                                style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87)),
                              ))),
                    ])
                  ],
                ))));
  }
}
