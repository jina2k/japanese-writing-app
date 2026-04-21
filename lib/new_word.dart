import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pwj/xml_cache.dart';
import 'bloc/word_holder_bloc.dart';
import 'draw_screen.dart';
import 'my_shared_preferences.dart';

class NewWord extends StatefulWidget {
  const NewWord({super.key});

  @override
  NewWordState createState() => NewWordState();
}

class NewWordState extends  State<NewWord> {
  String hiragana = "";
  String katakana = "";
  String keb = "";
  List<String> glossList = [""];
  bool isHiragana = false;
  String romaji = "";
  bool useKatakana = false;

  void loadWordWithIndex(int index) {
    var nthEntry = XMLDataManager().getNthEntry(index);

    // Get child elements' values
    var childValues = XMLDataManager().getChildElementsValues(nthEntry);
    keb = childValues['keb']!.join(", "); // only 1 var
    glossList = childValues['gloss']!;
    isHiragana = (childValues['isHiragana']!.join(", ") == 'true') ? true : false;

    hiragana = childValues['hiragana']!.join(", ");
    katakana = childValues['katakana']!.join(", ");

    romaji = childValues['romaji']!.join(", ");
  }

  Future<void> loadPrefs() async {
    var test = await MySharedPreferences.instance.getBooleanValue('katakana');
    setState(() {
      useKatakana = test;
    });
  }

  @override
  void initState()  {
    super.initState();
    final wordIndex = context.read<WordHolderBloc>().state.cachedWordIndex;
    loadWordWithIndex(wordIndex);
    loadPrefs();
  }

  @override
  Widget build(BuildContext context) {
    double marginHorizontal = 30;

    double containerWidth = MediaQuery.of(context).size.width - 2 * marginHorizontal;
    double textSize = MediaQuery.of(context).size.width / 5;

    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Center(
                  child: Text(
                    "New Word",
                    style: TextStyle(fontSize:40.0,
                        color: Color.fromRGBO(255, 255, 255, 0.87),
                        fontWeight: FontWeight.w600
                    ),
                    textAlign: TextAlign.center,
                  )
              ),
              Text(
                  "($romaji)",
                  style: TextStyle(
                      fontSize: 30,
                      color: Color.fromRGBO(255, 255, 255, 0.87),
                      fontWeight: FontWeight.w600
                  )
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: marginHorizontal),
                child: Text(
                  useKatakana ? katakana : hiragana,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: textSize,
                      color: Color.fromRGBO(255, 255, 255, 0.87),
                      fontWeight: FontWeight.w600
                  ),
                ),
              ),
              TextButton(
                child: Row(
                  mainAxisSize: MainAxisSize.min, // Minimize the row size to fit the content
                  children: <Widget>[
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: containerWidth - (marginHorizontal * 4), // Set your maximum width here
                      ),
                      child: Text("${glossList[0]}${isHiragana ? '' : ' ($keb)'}",
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 40)),
                    ), // The text
                    const SizedBox(width: 8), // Space between text and icon
                    const Icon(Icons.info, color: Color.fromRGBO(255, 255, 255, 0.87)), // The icon with color
                  ],
                ),
                onPressed: () {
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
                                      if (!isHiragana)
                                        Text(keb,
                                            style: const TextStyle(
                                                color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 30)),
                                      ListView.builder(
                                          shrinkWrap: true, // Limit the list view to its content
                                          physics: NeverScrollableScrollPhysics(), // Disable scrolling if you want
                                          itemCount: glossList.length,
                                          itemBuilder: (context, index) {
                                            return Text(glossList[index],
                                                style: const TextStyle(
                                                    color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 30));
                                          }),
                                  ]
                                )
                            )
                        );
                      });
                },
              ),
              SizedBox(
                  width: 150,
                  child: FilledButton(
                      style: const ButtonStyle(
                        backgroundColor: MaterialStatePropertyAll(Colors.blue),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const DrawScreen(type: 'Word', notList: true)));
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
