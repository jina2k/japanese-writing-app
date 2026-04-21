import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pwj/bloc/submit_counter_bloc.dart';
import 'package:pwj/bloc/word_holder_bloc.dart';
import 'package:pwj/mainpage.dart';
import 'package:pwj/xml_cache.dart';
import 'database_counts.dart';
import 'draw_screen.dart';
import 'my_shared_preferences.dart';
import 'new_word.dart';

class MultipleChoiceScreen extends StatefulWidget {
  final String type;
  final bool notList;

  const MultipleChoiceScreen({super.key, required this.type, required this.notList});

  @override
  MultipleChoiceScreenState createState() => MultipleChoiceScreenState();
}

class MultipleChoiceScreenState extends State<MultipleChoiceScreen> {
  late String hiraCharKey;
  late String hiraCharVal;
  late String kataCharKey;
  late String kataCharVal;
  late String keb;
  late List<String> glossList;
  late String hiragana;
  late String katakana;
  late String romaji;
  late bool isHiragana;
  late int wordIndex;
  bool useKatakana = false;
  bool _wrongDisplay = false;
  bool _rightDisplay = false;
  List<List<String>> glossLists = [];
  List<String> kebs = ['', '', '', ''];
  late List<String> otherHiras;
  late List<String> otherKatas;
  DatabaseManager dbManager = DatabaseManager();

  Map<String, String> hiraDict = {
    'あ': 'a',
    'う': 'u',
    'え': 'e',
    'お': 'o',
    'き': 'ki',
    'こ': 'ko',
    'さ': 'sa',
    'す': 'su',
    'せ': 'se',
    'そ': 'so',
    'ち': 'chi',
    'つ': 'tsu',
    'て': 'te',
    'ま': 'ma',
    'ら': 'ra',
    'る': 'ru',
    'ろ': 'ro',
    'を': 'wo',
    'い': 'i',
    'か': 'ka',
    'け': 'ke',
    'し': 'shi',
    'た': 'ta',
    'な': 'na',
    'に': 'ni',
    'ね': 'ne',
    'は': 'ha',
    'ほ': 'ho',
    'み': 'mi',
    'む': 'mu',
    'も': 'mo',
    'ゆ': 'yu',
    'り': 'ri',
    'れ': 're',
    'わ': 'wa',
    'く': 'ku',
    'と': 'to',
    'ぬ': 'nu',
    'の': 'no',
    'ひ': 'hi',
    'ふ': 'fu',
    'へ': 'he',
    'め': 'me',
    'や': 'ya',
    'よ': 'yo',
    'ん': 'n'
  };
  Map<String, String> kataDict = {
    'ケ': 'ke',
    'ノ': 'no',
    'モ': 'mo',
    'テ': 'te',
    'ヨ': 'yo',
    'シ': 'shi',
    'イ': 'i',
    'ツ': 'tsu',
    'ホ': 'ho',
    'ニ': 'ni',
    'ン': 'n',
    'ナ': 'na',
    'ネ': 'ne',
    'ス': 'su',
    'ヲ': 'wo',
    'ク': 'ku',
    'ユ': 'yu',
    'ア': 'a',
    'ワ': 'wa',
    'ヒ': 'hi',
    'ロ': 'ro',
    'ヤ': 'ya',
    'カ': 'ka',
    'ウ': 'u',
    'メ': 'me',
    'リ': 'ri',
    'ム': 'mu',
    'ミ': 'mi',
    'ヘ': 'he',
    'ヌ': 'nu',
    'マ': 'ma',
    'セ': 'se',
    'コ': 'ko',
    'レ': 're',
    'フ': 'fu',
    'ト': 'to',
    'キ': 'ki',
    'ソ': 'so',
    'チ': 'chi',
    'ハ': 'ha',
    'ラ': 'ra',
    'サ': 'sa',
    'タ': 'ta',
    'オ': 'o',
    'エ': 'e',
    'ル': 'ru'
  };
  int loadWord() {
    // 400 words free, 400 more with range selection when pay
    var randInt = Random().nextInt(100) + 1;
    var nthEntry = XMLDataManager().getNthEntry(randInt);

    // Get child elements' values
    var childValues = XMLDataManager().getChildElementsValues(nthEntry);
    keb = childValues['keb']!.join(", "); // only 1 var
    glossList = childValues['gloss']!;
    isHiragana = (childValues['isHiragana']!.join(", ") == 'true') ? true : false;

    hiragana = childValues['hiragana']!.join(", ");
    katakana = childValues['katakana']!.join(", ");
    romaji = childValues['romaji']!.join(", ");

    wordIndex = randInt;

    return randInt;
  }

  void loadWordWithIndex(int index) {
    var nthEntry = XMLDataManager().getNthEntry(index);

    // Get child elements' values
    var childValues = XMLDataManager().getChildElementsValues(nthEntry);

    setState(() {
      keb = childValues['keb']!.join(", "); // only 1 var
      glossList = childValues['gloss']!;
      isHiragana = (childValues['isHiragana']!.join(", ") == 'true') ? true : false;

      hiragana = childValues['hiragana']!.join(", ");
      katakana = childValues['katakana']!.join(", ");
      romaji = childValues['romaji']!.join(", ");
    });
  }

  void loadAllDefinitions(int index) {
    var random = Random();
    var uniqueNumbers = <int>{};
    uniqueNumbers.add(index);

    while (uniqueNumbers.length < 4) {
      int randomNumber = random.nextInt(100) + 1;
      uniqueNumbers.add(randomNumber);
    }

    var newList = uniqueNumbers.toList();
    newList.shuffle();
    int j = 0;
    for (var num in newList) {
      var nthEntry = XMLDataManager().getNthEntry(num);

      // Get child elements' values
      var childValues = XMLDataManager().getChildElementsValues(nthEntry);
      var kebOther = childValues['keb']!.join(", "); // only 1 var
      var isHiraganaOther = (childValues['isHiragana']!.join(", ") == 'true') ? true : false;
      var glossListThree = childValues['gloss']!;

      setState(() {
        if (!isHiraganaOther) {
          kebs[j] = kebOther;
        }
        glossLists.add(glossListThree);
      });
      j++;
    }
  }

  void loadKata() {
    var hiraKeys = hiraDict.keys.toList();
    var hiraIndex = Random().nextInt(hiraKeys.length);

    hiraCharKey = hiraKeys[hiraIndex];
    hiraCharVal = hiraDict[hiraCharKey]!;

    var kataKeys = kataDict.keys.toList();
    var kataIndex = Random().nextInt(kataKeys.length);

    kataCharKey = kataKeys[kataIndex];
    kataCharVal = kataDict[kataCharKey]!;

    var uniqueHiras = <String>{};
    uniqueHiras.add(hiraCharVal);

    while (uniqueHiras.length < 4) {
      int randomNumber = Random().nextInt(hiraKeys.length);
      uniqueHiras.add(hiraDict[hiraKeys[randomNumber]]!);
    }

    var newHiras = uniqueHiras.toList();
    newHiras.shuffle();

    otherHiras = List.of(newHiras);

    var uniqueKatas = <String>{};
    uniqueKatas.add(kataCharVal);

    while (uniqueKatas.length < 4) {
      int randomNumber = Random().nextInt(kataKeys.length);
      uniqueKatas.add(kataDict[kataKeys[randomNumber]]!);
    }

    var newKatas = uniqueKatas.toList();
    newKatas.shuffle();

    otherKatas = List.of(newKatas);
  }

  @override
  void initState() {
    super.initState();
    loadKata();
    wordIndex = context.read<WordHolderBloc>().state.cachedWordIndex;
    loadWordWithIndex(wordIndex);
    loadAllDefinitions(wordIndex);
  }

  @override
  Widget build(BuildContext context) {
    double marginHorizontal = 30;

    double containerWidth = MediaQuery.of(context).size.width - 2 * marginHorizontal;
    double textSize = MediaQuery.of(context).size.width / 5;
    double buttonHeight = MediaQuery.of(context).size.height / 8;

    String kek = widget.type == "Hiragana"
        ? hiraCharKey
        : widget.type == "Katakana"
        ? kataCharKey
        : useKatakana ? katakana : hiragana;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color.fromRGBO(255, 255, 255, 0.87)),
              onPressed: () {
                // Define your navigation logic here
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MainPage()),
                );
              },
            ),
            title: Text('${widget.type} Practice', style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87))),
            centerTitle: true,
            backgroundColor: Colors.black,
          ),
          body: Center(
              child:Column(
                children: [
                  widget.type == "Word" ?
                  Text(kek, style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: textSize))
                  : Text(kek, style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: textSize)),
                  //SizedBox(height: buttonHeight / 2),
                  Container(
                    height: buttonHeight * 4 + 60,
                    child: ListView.builder(
                      itemCount: glossLists.length,
                      itemBuilder: (context, index) {
                        return  Column(
                          children: [widget.type == "Word" ?
                            GestureDetector(
                              onLongPress: () {
                                // Action when the button is pressed
                                showModalBottomSheet(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return Container(
                                          padding: const EdgeInsets.all(20),
                                          color: Colors.black,
                                          child: SingleChildScrollView(
                                              child: Column(mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Text("Definitions:",
                                                        style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 40)),
                                                    const SizedBox(height: 10), // Space between title and list
                                                    if (!kebs[index].isEmpty)
                                                      Text(kebs[index],
                                                          style: const TextStyle(
                                                              color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 30)),
                                                    ListView.builder(
                                                        shrinkWrap: true, // Limit the list view to its content
                                                        physics: NeverScrollableScrollPhysics(), // Disable scrolling if you want
                                                        itemCount: 3,
                                                        itemBuilder: (context, index2) {
                                                          return Text(glossLists[index][index2],
                                                              style: const TextStyle(
                                                                  color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 30));
                                                        }),
                                                  ]
                                              )
                                          )
                                      );
                                    }
                                );
                              },
                              child: SizedBox(
                                  width: containerWidth,
                                  height: buttonHeight,
                                  child: FilledButton(
                                      style: ButtonStyle(backgroundColor: MaterialStatePropertyAll(Colors.blue)),
                                      child:Row(
                                        mainAxisSize: MainAxisSize.min, // Minimize the row size to fit the content
                                        children: <Widget>[
                                          Container(
                                            constraints: BoxConstraints(
                                              maxWidth: containerWidth - (marginHorizontal * 4), // Set your maximum width here
                                            ),
                                            child: Text("${glossLists[index][0]}${kebs[index].isEmpty ? '' : ' (${kebs[index]})'}",
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 40)),
                                          ), // The text
                                          const SizedBox(width: 8), // Space between text and icon
                                          const Icon(Icons.info, color: Color.fromRGBO(255, 255, 255, 0.87)), // The icon with color
                                        ],
                                      ),
                                      onPressed: () async {
                                        bool correct = true;
                                        for (int k = 0; k < glossLists[index].length; k++) {
                                          if (k < glossList.length) {
                                            if (glossLists[index][k] != glossList[k]) {
                                              correct = false;
                                              break;
                                            }
                                          }
                                        }
                                        if (correct) {
                                          await dbManager.incrementCount(wordIndex);
                                          setState(() {
                                            int prevSubmit = BlocProvider.of<SubmitCounterBloc>(context, listen: false)
                                                .state
                                                .successfulSubmit;
                                            BlocProvider.of<SubmitCounterBloc>(context)
                                                .add(UpdateSuccessCounterEvent(newSuccess: prevSubmit + 1));
                                            // show ad every 10 times prevSubmit + 1 % 10,
                                            _rightDisplay = true;
                                          });
                                        }
                                        else {
                                          setState(() {
                                            _wrongDisplay = true;
                                          });
                                        }
                                        //logic to move to next word
                                        Future.delayed(Duration(seconds: 1)).then((_) async {
                                          setState(() {
                                            // only loads word, need to refresh characters for kana, and also wipe boxes
                                            int newIndex = loadWord();
                                            BlocProvider.of<WordHolderBloc>(context)
                                                .add(UpdateWordEvent(newIndex: newIndex));
                                            // force dispose
                                            kebs = ['', '', '', ''];
                                            glossLists = [];
                                            loadAllDefinitions(newIndex);
                                          });
                                          //route to the new word page or stay on page
                                          int checkNew = await dbManager
                                              .getCount(wordIndex);
                                          if (checkNew == 0) {
                                            Navigator.pushReplacement(context,
                                              MaterialPageRoute(builder: (context) => NewWord()),
                                            );
                                          }
                                          else {
                                            BlocProvider.of<WordHolderBloc>(context).add(UpdateMultipleChoiceEvent(newChoice: true));
                                            //route or stay on page.
                                            int coinflip = Random().nextInt(2);
                                            if (coinflip == 0) {
                                              setState(() {
                                                _rightDisplay = false;
                                                _wrongDisplay = false;
                                              });
                                            }
                                            else {
                                              BlocProvider.of<WordHolderBloc>(context).add(UpdateMultipleChoiceEvent(newChoice: false));
                                              Navigator.pushReplacement(context,
                                                MaterialPageRoute(builder: (context) => DrawScreen(type: widget.type, notList: widget.notList)),
                                              );
                                            }
                                          }
                                        });
                                      }
                                  )
                              ),
                            ) : SizedBox(
                                  width: containerWidth,
                                  height: buttonHeight,
                                  child: FilledButton(
                                      style: ButtonStyle(backgroundColor: MaterialStatePropertyAll(Colors.blue)),
                                      child:Row(
                                        mainAxisSize: MainAxisSize.min, // Minimize the row size to fit the content
                                        children: <Widget>[
                                          Container(
                                            constraints: BoxConstraints(
                                              maxWidth: containerWidth - (marginHorizontal * 4), // Set your maximum width here
                                            ),
                                            child: Text(widget.type == 'Katakana' ? otherKatas[index] : otherHiras[index],
                                                style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 40)),
                                          ),
                                        ],
                                      ),
                                      onPressed: () {
                                        bool correct = widget.type == 'Katakana' ? otherKatas[index] == kataCharVal : otherHiras[index] == hiraCharVal;

                                        if (correct) {
                                          setState(() {
                                            int prevSubmit = BlocProvider.of<SubmitCounterBloc>(context, listen: false)
                                                .state
                                                .successfulSubmit;
                                            BlocProvider.of<SubmitCounterBloc>(context)
                                                .add(UpdateSuccessCounterEvent(newSuccess: prevSubmit + 1));
                                            // show ad every 10 times prevSubmit + 1 % 10,
                                            _rightDisplay = true;
                                          });
                                        }
                                        else {
                                          setState(() {
                                            _wrongDisplay = true;
                                          });
                                        }
                                        //logic to move to next word
                                        Future.delayed(Duration(seconds: 1)).then((_) async {
                                          setState(() {
                                            // force dispose
                                            otherKatas = [];
                                            otherHiras = [];

                                            loadKata();
                                          });
                                          //route or stay on page.
                                          int coinflip = Random().nextInt(2);
                                          if (coinflip == 0) {
                                            BlocProvider.of<WordHolderBloc>(context).add(UpdateMultipleChoiceEvent(newChoice: true));
                                            setState(() {
                                              _rightDisplay = false;
                                              _wrongDisplay = false;
                                            });
                                          }
                                          else {
                                            BlocProvider.of<WordHolderBloc>(context).add(UpdateMultipleChoiceEvent(newChoice: false));
                                            Navigator.pushReplacement(context,
                                              MaterialPageRoute(builder: (context) => DrawScreen(type: widget.type, notList: widget.notList)),
                                            );
                                          }
                                        });
                                      }
                                  )
                            ),
                            SizedBox(height: 15)
                          ]
                        );
                      }
                    )
                  )
                ]
              )
            )

        ),
        if (_wrongDisplay)
          Positioned.fill(
            child: Material(
              color: Colors.black.withOpacity(1), // block out outside
              child: Container(
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Center(
                      child: Text(
                        "Wrong!",
                        style: TextStyle(fontSize: textSize,
                          color: Color.fromRGBO(255, 255, 255, 0.87),
                          fontWeight: FontWeight.w600
                        ),
                        textAlign: TextAlign.center,
                      )
                    ),
                    Icon(Icons.cancel_outlined, color: Colors.red, size: 200),
                    Text("Answer was: ${widget.type == 'Word' ? glossList[0] : widget.type == 'Katakana' ? kataCharVal : hiraCharVal}",
                      style: TextStyle(fontSize: textSize / 2,
                          color: Color.fromRGBO(255, 255, 255, 0.87),
                          fontWeight: FontWeight.w600
                      ),
                      textAlign: TextAlign.center
                    )
                  ]
                ),
              ),
            ),
          ),
        if (_rightDisplay)
          Positioned.fill(
            child: Material(
              color: Colors.black.withOpacity(1), // block out outside
              child: Container(
                alignment: Alignment.center,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Center(
                          child: Text(
                            "Correct!",
                            style: TextStyle(fontSize: textSize,
                                color: Color.fromRGBO(255, 255, 255, 0.87),
                                fontWeight: FontWeight.w600
                            ),
                            textAlign: TextAlign.center,
                          )
                      ),
                      Icon(Icons.check_circle_outline, color: Colors.green, size: 200),
                    ]
                ),
              ),
            ),
          ),
      ]
    );
  }
}