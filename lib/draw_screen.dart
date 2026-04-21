import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart' as gml;
import 'package:pwj/bloc/submit_counter_bloc.dart';
import 'package:pwj/bloc/word_holder_bloc.dart';
import 'package:pwj/mainpage.dart';
import 'package:pwj/multiplechoice_screen.dart';
import 'package:pwj/tflite_models.dart';
import 'package:pwj/xml_cache.dart';
import 'package:screenshot/screenshot.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'bloc/character_boxes_bloc.dart';
import 'database_counts.dart';
import 'my_shared_preferences.dart';
import 'new_word.dart';

class DrawScreen extends StatefulWidget {
  final String type;
  final bool notList;

  const DrawScreen({super.key, required this.type, required this.notList});

  @override
  DrawScreenState createState() => DrawScreenState();
}

class DrawScreenState extends State<DrawScreen> {
  var offsets = <Offset>[];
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
  bool useGoogleAI = false;
  bool secondStage = false;
  bool _wrongDisplay = false;
  bool _rightDisplay = false;
  DatabaseManager dbManager = DatabaseManager();

  Uint8List? _imageFile;
  // 5 strings that are constantly replaced as user updates strokes
  List<String> finalResult = ["", "", "", "", ""];

  //Create an instance of ScreenshotController
  ScreenshotController screenshotController = ScreenshotController();

  void captureImage(double width, double height, bool isKatakana) async {
    _imageFile = await screenshotController.capture();

    setState(() {
      useGoogleAI ? googleInference(isKatakana) : performInference(_imageFile!, isKatakana);
    }); // Update the state to reflect the new image
  }

  //Float32List
  Future<List> convertImageToGrayscaleTensor(Uint8List imageBytes, {int inputSize = 128}) async {
    // Decode the image from bytes
    img.Image? image = img.decodeImage(imageBytes);
    if (image == null) return Float32List(0);

    // Convert the image to grayscale and resize it
    img.Image resizedImg = img.copyResize(img.grayscale(image), width: inputSize, height: inputSize);

    // Initialize a Float32List for the 1D tensor
    var tensor = Float32List(inputSize * inputSize);

    // Fill the tensor with normalized grayscale values
    for (var y = 0; y < inputSize; y++) {
      for (var x = 0; x < inputSize; x++) {
        var pixel = resizedImg.getPixel(x, y);
        tensor[y * inputSize + x] = img.getLuminance(pixel) / 255.0;
      }
    }

    // Return the 1D tensor
    return tensor.reshape([1, inputSize, inputSize, 1]);
  }

  List<String> hiraLabels = ['A', 'B', 'C'];
  List<String> hiraALabels = ['あ', 'う', 'え', 'お', 'き', 'こ', 'さ', 'す', 'せ', 'そ', 'ち', 'つ', 'て', 'ま', 'ら', 'る', 'ろ', 'を'];
  List<String> hiraBLabels = ['い', 'か', 'け', 'し', 'た', 'な', 'に', 'ね', 'は', 'ほ', 'み', 'む', 'も', 'ゆ', 'り', 'れ', 'わ'];
  List<String> hiraCLabels = ['く', 'と', 'ぬ', 'の', 'ひ', 'ふ', 'へ', 'め', 'や', 'よ', 'ん'];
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

  List<String> kataLabels = ['A', 'B', 'C', 'D'];
  List<String> kataALabels = [
    'エ',
    'オ',
    'カ',
    'キ',
    'コ',
    'ス',
    'セ',
    'チ',
    'テ',
    'ナ',
    'ニ',
    'ヌ',
    'ネ',
    'ホ',
    'マ',
    'ミ',
    'モ',
    'ヤ',
    'ユ',
    'ヨ',
    'ロ'
  ];
  List<String> kataBLabels = ['イ', 'ト', 'ハ', 'ヒ', 'ヘ', 'ム', 'ル', 'レ'];
  List<String> kataCLabels = ['ア', 'ウ', 'ク', 'ケ', 'サ', 'タ', 'フ', 'ラ', 'ワ', 'ヲ'];
  List<String> kataDLabels = ['シ', 'ソ', 'ツ', 'ノ', 'メ', 'リ', 'ン'];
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

  @override
  void initState() {
    super.initState();
    checkPrefs();
    loadKata();
    wordIndex = context.read<WordHolderBloc>().state.cachedWordIndex;
    loadWordWithIndex(wordIndex);
  }

  Future<void> checkPrefs() async {
    // use katakana in word if preferences says to use it.
    useKatakana = await MySharedPreferences.instance.getBooleanValue('katakana');
    useGoogleAI = await MySharedPreferences.instance.getBooleanValue('proprietaryAI');
  }

  Future<void> loadKata() async {
    var hiraKeys = hiraDict.keys.toList();
    var hiraIndex = Random().nextInt(hiraKeys.length);

    hiraCharKey = hiraKeys[hiraIndex];
    hiraCharVal = hiraDict[hiraCharKey]!;

    var kataKeys = kataDict.keys.toList();
    var kataIndex = Random().nextInt(kataKeys.length);

    kataCharKey = kataKeys[kataIndex];
    kataCharVal = kataDict[kataCharKey]!;
  }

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

  Future<void> loadWordWithIndex(int index) async {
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

  List<List<gml.StrokePoint>> convertOffsetsToStrokePoints(List<Offset> offsets) {
    List<List<gml.StrokePoint>> strokePointsLists = [];
    List<gml.StrokePoint> currentList = [];

    for (var offset in offsets) {
      // Check for delimiter
      if (offset == Offset(0, 0)) {
        if (currentList.isNotEmpty) {
          strokePointsLists.add(currentList);
          currentList = [];
        }
      } else {
        var strokePoint = gml.StrokePoint(
          x: offset.dx,
          y: offset.dy,
          t: DateTime.now().millisecondsSinceEpoch, // Timestamp
        );
        currentList.add(strokePoint);
      }
    }

    // Add the last list if it's not empty
    if (currentList.isNotEmpty) {
      strokePointsLists.add(currentList);
    }

    return strokePointsLists;
  }

  void googleInference(bool isKatakana) async {
    List<gml.Stroke> strokes = [];
    List<List<gml.StrokePoint>> strokePointLists = convertOffsetsToStrokePoints(offsets);

    for (var strokePoints in strokePointLists) {
      gml.Stroke stroke = gml.Stroke();
      stroke.points = strokePoints;
      strokes.add(stroke);
    }

    gml.Ink ink = gml.Ink();
    ink.strokes = strokes;

    final List<gml.RecognitionCandidate> candidates = await TFLiteModelManager().googleAI.recognize(ink);

    var hiraganaCandidates = candidates
        .where((candidate) => candidate.text.length == 1 && checkHiragana(candidate.text))
        .map((candidate) => candidate.text)
        .take(5)
        .toList();
    var katakanaCandidates = candidates
        .where((candidate) => candidate.text.length == 1 && checkKatakana(candidate.text))
        .map((candidate) => candidate.text)
        .take(5)
        .toList();

    //top 5
    setState(() {
      if (isKatakana) {
        for (int i = 0; i < katakanaCandidates.length; i++) {
          finalResult[i] = katakanaCandidates[i];
        }
      } else {
        for (int i = 0; i < hiraganaCandidates.length; i++) {
          finalResult[i] = hiraganaCandidates[i];
        }
      }
    });
  }

  //Based on Unicode blocks depicted in Wikipedia.
  bool checkHiragana(String char) {
    return char.codeUnitAt(0) >= 0x3041 && char.codeUnitAt(0) <= 0x3096;
  }

  bool checkKatakana(String char) {
    return char.codeUnitAt(0) >= 0x30A1 && char.codeUnitAt(0) <= 0x30FA;
  }

  void performInference(Uint8List imageBytes, bool isKatakana) async {
    // Convert the image to a tensor suitable for inference
    List inputTensor = await convertImageToGrayscaleTensor(imageBytes);

    // Assuming the output tensor shape is [1, number_of_classes] for a classification model
    int numberOfClasses = isKatakana ? 4 : 3; // Replace with your model's number of classes
    // Create a List to hold the output tensor with the correct shape
    var outputTensor = List.generate(1, (_) => List.filled(numberOfClasses, 0.0));

    if (isKatakana) {
      TFLiteModelManager().kataLabel.run(inputTensor, outputTensor);
    } else {
      // Run the model
      TFLiteModelManager().hiraLabel.run(inputTensor, outputTensor);
    }

    // Flatten the output tensor
    List<double> probabilities = outputTensor[0];

    // Create a list of indices (0, 1, 2, ..., numberOfClasses - 1)
    List<int> classIndices = List.generate(numberOfClasses, (i) => i);

    // Sort the indices based on the probability values in descending order
    classIndices.sort((a, b) => probabilities[b].compareTo(probabilities[a]));

    // Map the sorted indices to class labels and probabilities
    var predictedClasses = classIndices
        .map((index) =>
            {'class': isKatakana ? kataLabels[index] : hiraLabels[index], 'probability': probabilities[index]})
        .toList();

    var predictedKanaClasses = [];
    List<String> pred = [];
    if (!isKatakana) {
      // use Hira
      switch (predictedClasses[0]['class']) {
        case 'A':
          predictedKanaClasses = await performInference2(inputTensor, hiraALabels.length, hiraALabels, "A", isKatakana);
          break;
        case 'B':
          predictedKanaClasses = await performInference2(inputTensor, hiraBLabels.length, hiraBLabels, "B", isKatakana);
          break;
        default:
          predictedKanaClasses = await performInference2(inputTensor, hiraCLabels.length, hiraCLabels, "C", isKatakana);
          break;
      }

      pred.add(predictedKanaClasses[0]);
      pred.add(predictedKanaClasses[1]);
      pred.add(predictedKanaClasses[2]);

      switch (predictedClasses[1]['class']) {
        case 'A':
          predictedKanaClasses = await performInference2(inputTensor, hiraALabels.length, hiraALabels, "A", isKatakana);
          break;
        case 'B':
          predictedKanaClasses = await performInference2(inputTensor, hiraBLabels.length, hiraBLabels, "B", isKatakana);
          break;
        default:
          predictedKanaClasses = await performInference2(inputTensor, hiraCLabels.length, hiraCLabels, "C", isKatakana);
          break;
      }

      pred.add(predictedKanaClasses[0]);
      pred.add(predictedKanaClasses[1]);
    } else {
      // use Kata
      switch (predictedClasses[0]['class']) {
        case 'A':
          predictedKanaClasses = await performInference2(inputTensor, kataALabels.length, kataALabels, "A", isKatakana);
          break;
        case 'B':
          predictedKanaClasses = await performInference2(inputTensor, kataBLabels.length, kataBLabels, "B", isKatakana);
          break;
        case 'C':
          predictedKanaClasses = await performInference2(inputTensor, kataCLabels.length, kataCLabels, "C", isKatakana);
          break;
        default:
          predictedKanaClasses = await performInference2(inputTensor, kataDLabels.length, kataDLabels, "D", isKatakana);
          break;
      }
      pred.add(predictedKanaClasses[0]);
      pred.add(predictedKanaClasses[1]);
      pred.add(predictedKanaClasses[2]);

      switch (predictedClasses[1]['class']) {
        case 'A':
          predictedKanaClasses = await performInference2(inputTensor, kataALabels.length, kataALabels, "A", isKatakana);
          break;
        case 'B':
          predictedKanaClasses = await performInference2(inputTensor, kataBLabels.length, kataBLabels, "B", isKatakana);
          break;
        case 'C':
          predictedKanaClasses = await performInference2(inputTensor, kataCLabels.length, kataCLabels, "C", isKatakana);
          break;
        default:
          predictedKanaClasses = await performInference2(inputTensor, kataDLabels.length, kataDLabels, "D", isKatakana);
          break;
      }
      pred.add(predictedKanaClasses[0]);
      pred.add(predictedKanaClasses[1]);
    }

    // after storing the results in a list, then populate the below
    setState(() {
      finalResult = List.of(pred);
    });
  }

  // top 3 predictions for a model.
  Future<List<String>> performInference2(
      List inputTensor, int numberOfClasses, List<String> values, String modelName, bool isKatakana) async {
    // Create a List to hold the output tensor with the correct shape
    var outputTensor = List.generate(1, (_) => List.filled(numberOfClasses, 0.0));

    if (!isKatakana) {
      switch (modelName) {
        case "A":
          TFLiteModelManager().hiraA.run(inputTensor, outputTensor);
          break;
        case "B":
          TFLiteModelManager().hiraB.run(inputTensor, outputTensor);
          break;
        default:
          TFLiteModelManager().hiraC.run(inputTensor, outputTensor);
          break;
      }
    } else {
      switch (modelName) {
        case "A":
          TFLiteModelManager().kataA.run(inputTensor, outputTensor);
          break;
        case "B":
          TFLiteModelManager().kataB.run(inputTensor, outputTensor);
          break;
        case "C":
          TFLiteModelManager().kataC.run(inputTensor, outputTensor);
          break;
        default:
          TFLiteModelManager().kataD.run(inputTensor, outputTensor);
          break;
      }
    }

    // Flatten the output tensor
    List<double> probabilities = outputTensor[0];

    // Create a list of indices (0, 1, 2, ..., numberOfClasses - 1)
    List<int> classIndices = List.generate(numberOfClasses, (i) => i);

    // Sort the indices based on the probability values in descending order
    classIndices.sort((a, b) => probabilities[b].compareTo(probabilities[a]));

    // Map the sorted indices to class labels and probabilities
    var predictedClasses =
        classIndices.map((index) => {'class': values[index], 'probability': probabilities[index]}).toList();

    return [
      predictedClasses[0]['class'] as String,
      predictedClasses[1]['class'] as String,
      predictedClasses[2]['class'] as String
    ];
  }

  @override
  void dispose() {
    offsets = [];
    glossList = [];

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenRatio = MediaQuery.of(context).size.height / MediaQuery.of(context).size.width;
    // if screenRatio > 1.5,
    // if screenRatio >= 2.0

    bool notSideOfScreen = screenRatio > 1.5;
    bool reallyBigScreen = screenRatio >= 2.0;

    double statusSize = MediaQuery.of(context).size.width / 5;
    double boxesOnTopSize = (MediaQuery.of(context).size.width - 20) / 8;
    double iconButtonSize = reallyBigScreen ? boxesOnTopSize + 20 : (boxesOnTopSize + 10);
    double buttonsOnBottom = reallyBigScreen ? iconButtonSize : 70;
    double hintSubmit = reallyBigScreen ? buttonsOnBottom + 30 : buttonsOnBottom;
    double iconSize = boxesOnTopSize / 2;
    double textSize = reallyBigScreen ? (MediaQuery.of(context).size.width / 15) + 20 : notSideOfScreen ? (MediaQuery.of(context).size.width / 15) + 10 : MediaQuery.of(context).size.width / 15;

    double containerHeight = (MediaQuery.of(context).size.height - 150) / 2;
    double containerWidth = containerHeight;
    double marginHorizontal = reallyBigScreen ? 30 : 60;

    double characterBoxWidth = containerWidth / 5;

    double borderWidth = 2;

    String kek = widget.type == "Hiragana"
        ? hiraCharVal
        : widget.type == "Katakana"
            ? kataCharVal
            : "${glossList[0]}${isHiragana ? '' : ' ($keb)'}";

    return Stack(
      children: [
        BlocProvider(
          create: (_) => CharacterBoxesBloc(widget.type == 'Word' ? hiragana.length : 1),
          child: Scaffold(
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
                title:
                    Text('${widget.type} Practice', style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87))),
                centerTitle: true,
                backgroundColor: Colors.black,
              ),
              body: BlocBuilder<CharacterBoxesBloc, CharacterBoxesState>(
                builder: (context, state) {
                  return
                    Column(
                      children: [
                    widget.type == "Word"
                        ? TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero, // Remove padding from the button
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap, // Minimize the tap target size
                            ).copyWith(
                              overlayColor: MaterialStateProperty.all(Colors.transparent), // Optional: Removes the default overlay color on press
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min, // Minimize the row size to fit the content
                              children: <Widget>[
                                Container(
                                  constraints: BoxConstraints(
                                    maxWidth: containerWidth - (marginHorizontal * 2), // Set your maximum width here
                                  ),
                                  child: Text(kek,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: const Color.fromRGBO(255, 255, 255, 0.87), fontSize: textSize)),
                                ), // The text
                                const SizedBox(width: 5), // Space between text and icon
                                const Icon(Icons.info,
                                    color: Color.fromRGBO(255, 255, 255, 0.87)), // The icon with color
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
                                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                                          const Text("Definitions:",
                                              style:
                                                  TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: 40)),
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
                                        ])));
                                  });
                            },
                          )
                        : Text(kek, style: TextStyle(color: const Color.fromRGBO(255, 255, 255, 0.87), fontSize: textSize)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                      if (widget.type == "Word")
                        Wrap(
                          alignment: WrapAlignment.center, // Center alignment
                          children: List.generate(state.boxes.length, (index) {
                            // dependent on string length
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              width: characterBoxWidth, // Specify width
                              height: characterBoxWidth, // Specify height
                              decoration: BoxDecoration(
                                color: Colors.black, // Black background color
                                border: Border.all(color: Colors.grey, width: 2), // Gray border
                                borderRadius: BorderRadius.circular(10), // Rounded border
                              ),
                              child: Center(
                                child: Text(
                                  state.boxes[index], //populate with user input, but correct answer is hiragana[index]
                                  style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: (characterBoxWidth - 6) / 2),
                                ),
                              ),
                            );
                          }),
                        )
                      else
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: characterBoxWidth, // Specify width
                          height: characterBoxWidth, // Specify height
                          decoration: BoxDecoration(
                            color: Colors.black, // Black background color
                            border: Border.all(color: Colors.grey, width: 2), // Gray border
                            borderRadius: BorderRadius.circular(10), // Rounded border
                          ),
                          child: Center(
                            child: Text(
                              state.boxes[0], // correct answer is hira/kataCharKey
                              style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87), fontSize: (characterBoxWidth - 6) / 2),
                            ),
                          ),
                        ),
                      //add a button here for deleting the previous character
                    reallyBigScreen ? Container() : Container(
                        margin: EdgeInsets.fromLTRB(4, 0, 0, 0),
                        child: ElevatedButton(
                            style: ButtonStyle(padding: MaterialStateProperty.all(EdgeInsets.zero), backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue), minimumSize: MaterialStateProperty.all(Size(iconButtonSize, boxesOnTopSize)), alignment: Alignment.center),
                            onPressed: () {
                              BlocProvider.of<CharacterBoxesBloc>(context).add(
                                RemoveLastStringEvent(),
                              );
                            },
                            child: Icon(Icons.backspace, color: Color.fromRGBO(255, 255, 255, 0.87), size: iconSize)
                        ),
                      ),
                    ]),
                    reallyBigScreen ? Container(
                      margin: EdgeInsets.fromLTRB(4, 0, 0, 0),
                      child: ElevatedButton(
                          style: ButtonStyle(padding: MaterialStateProperty.all(EdgeInsets.zero), backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue), minimumSize: MaterialStateProperty.all(Size(iconButtonSize, boxesOnTopSize)), alignment: Alignment.center),
                          onPressed: () {
                            BlocProvider.of<CharacterBoxesBloc>(context).add(
                              RemoveLastStringEvent(),
                            );
                          },
                          child: Icon(Icons.backspace, color: Color.fromRGBO(255, 255, 255, 0.87), size: iconSize)
                      ),
                    ) : Container(),
                        Stack(
                            children:[
                              Align(
                                  alignment:Alignment.center,
                                  child:
                                  Stack(
                                    children: [

                                      Container(
                                        margin: EdgeInsets.fromLTRB(0, 5, 0, 5),
                                        child: Image.asset('assets/blacksquare.png',
                                            fit: BoxFit.cover, width: containerWidth, height: containerHeight),
                                      ),
                                      Container(
                                        margin: EdgeInsets.fromLTRB(0, 5, 0, 5),
                                        width: containerWidth,
                                        height: containerHeight,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey, width: borderWidth),
                                        ),
                                        child: GestureDetector(
                                            onPanUpdate: (details) {
                                              setState(() {
                                                Offset localPosition = details.localPosition;
                                                if (localPosition.dx >= borderWidth &&
                                                    localPosition.dy >= borderWidth &&
                                                    localPosition.dx <= containerWidth - (2 * borderWidth) &&
                                                    localPosition.dy <= containerHeight - (2 * borderWidth)) {
                                                  offsets.add(details.localPosition);
                                                }
                                              });
                                            },
                                            onPanEnd: (details) {
                                              setState(() {
                                                captureImage(containerWidth, containerHeight,
                                                    widget.type == 'Word' ? useKatakana : widget.type == 'Katakana');
                                                offsets.add(const Offset(0, 0));
                                              });
                                            },
                                            child: Screenshot(
                                                controller: screenshotController,
                                                child: CustomPaint(
                                                  painter: KanaPainter(offsets),
                                                ))),
                                      ),
                                    ],
                                  )
                              ),
                              Positioned.fill(
                                child:
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: notSideOfScreen ? Container() :
                                  Column(
                                      mainAxisSize: MainAxisSize.min, // Column occupies only the space needed for its children
                                      mainAxisAlignment: MainAxisAlignment.center, // Vertically center the contents of the Column
                                      children: [
                                        Container(
                                            margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
                                            child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                    minimumSize: Size(marginHorizontal-10, boxesOnTopSize), // Set the minimum size
                                                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                                    backgroundColor: Colors.blue
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    secondStage = false;
                                                    int firstIndex = -1;
                                                    int secondIndex = -1;
                                                    for (var i = offsets.length - 1; i > 0; i--) {
                                                      if (i == offsets.length - 1) {
                                                        firstIndex = i;
                                                      } else {
                                                        if (offsets[i] == const Offset(0, 0)) {
                                                          secondIndex = i;
                                                          break;
                                                        }
                                                      }
                                                    }
                                                    if (secondIndex == -1) {
                                                      offsets.clear();
                                                    } else {
                                                      offsets.removeRange(secondIndex, firstIndex);
                                                    }
                                                    if (offsets.isEmpty) {
                                                      finalResult = ["", "", "", "", ""];
                                                    } else {
                                                      captureImage(containerWidth, containerHeight,
                                                          widget.type == 'Word' ? useKatakana : widget.type == 'Katakana');
                                                    }
                                                  });
                                                },
                                                child: const Icon(Icons.undo_rounded, color: const Color.fromRGBO(255, 255, 255, 0.87))
                                            )
                                        ),
                                        Container(
                                            margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
                                            child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                    minimumSize: Size(marginHorizontal-10, boxesOnTopSize), // Set the minimum size
                                                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                                    backgroundColor: Colors.blue
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    secondStage = false;
                                                    offsets.clear();
                                                    finalResult = ["", "", "", "", ""];
                                                  });
                                                },
                                                child: const Icon(Icons.delete, color: const Color.fromRGBO(255, 255, 255, 0.87))
                                            )
                                        ),
                                      ]
                                  ),


                                ),
                              )
                            ]
                        ),


                    Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // top 5 predictions
                          ...List.generate(5, (index) {
                            return Container(
                              width: characterBoxWidth,
                              height: characterBoxWidth,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey, width: borderWidth),
                              ),
                              child: Center(
                                child: TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero, // Remove padding from the button
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap, // Minimize the tap target size
                                    ).copyWith(
                                      overlayColor: MaterialStateProperty.all(Colors.transparent), // Optional: Removes the default overlay color on press
                                    ),
                                    onPressed: () {
                                      if (useGoogleAI) {
                                        BlocProvider.of<CharacterBoxesBloc>(context).add(
                                          PopulateStringEvent(character: finalResult[index]),
                                        );
                                        setState(() {
                                          secondStage = false;
                                          offsets.clear();
                                          finalResult = ["", "", "", "", ""];
                                        });
                                      } else {
                                        // we need to add something here where the final result array changes if in a select few options.
                                        // basically, if in array, reset list, keep going until the end. and then populate.
                                        var predictions = newPredictions(finalResult[index]);
                                        if (predictions.isEmpty || secondStage) {
                                          BlocProvider.of<CharacterBoxesBloc>(context).add(
                                            PopulateStringEvent(character: finalResult[index]),
                                          );
                                          setState(() {
                                            secondStage = false;
                                            offsets.clear();
                                            finalResult = ["", "", "", "", ""];
                                          });
                                        } else {
                                          setState(() {
                                            secondStage = true;
                                            finalResult = predictions;
                                          });
                                        }
                                      }
                                    },
                                    child: Text(finalResult[index],
                                        style: TextStyle(
                                          color: const Color.fromRGBO(255, 255, 255, 0.87),
                                          fontSize: (characterBoxWidth - 6) / 2,
                                        ))),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    notSideOfScreen ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                            margin: EdgeInsets.fromLTRB(marginHorizontal, 10, 5, 0),
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    minimumSize: Size(iconButtonSize, boxesOnTopSize), // Set the minimum size
                                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                    backgroundColor: Colors.blue
                                ),
                                onPressed: () {
                                  setState(() {
                                    secondStage = false;
                                    int firstIndex = -1;
                                    int secondIndex = -1;
                                    for (var i = offsets.length - 1; i > 0; i--) {
                                      if (i == offsets.length - 1) {
                                        firstIndex = i;
                                      } else {
                                        if (offsets[i] == const Offset(0, 0)) {
                                          secondIndex = i;
                                          break;
                                        }
                                      }
                                    }
                                    if (secondIndex == -1) {
                                      offsets.clear();
                                    } else {
                                      offsets.removeRange(secondIndex, firstIndex);
                                    }
                                    if (offsets.isEmpty) {
                                      finalResult = ["", "", "", "", ""];
                                    } else {
                                      captureImage(containerWidth, containerHeight,
                                          widget.type == 'Word' ? useKatakana : widget.type == 'Katakana');
                                    }
                                  });
                                },
                                child: const Icon(Icons.undo_rounded, color: const Color.fromRGBO(255, 255, 255, 0.87)))),
                        Container(
                            margin: EdgeInsets.fromLTRB(5, 10, marginHorizontal, 0),
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    minimumSize: Size(buttonsOnBottom, boxesOnTopSize), // Set the minimum size
                                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                    backgroundColor: Colors.blue
                                ),
                                onPressed: () {
                                  setState(() {
                                    secondStage = false;
                                    offsets.clear();
                                    finalResult = ["", "", "", "", ""];
                                  });
                                },
                                child: const Icon(Icons.delete, color: const Color.fromRGBO(255, 255, 255, 0.87)))),
                      ]
                    ) : Container(),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.type == "Word")
                            Container(
                                margin: EdgeInsets.fromLTRB(marginHorizontal + 20, 5, 5, 0),
                                child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: Size(hintSubmit, boxesOnTopSize), // Set the minimum size
                                      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                      backgroundColor: Colors.blue
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        // if ((prevCounter + 1) % 3 == 0) {
                                        //   int numberOfHints = (prevCounter + 1) ~/ 3;
                                        //   for (int j = 0; j < numberOfHints; j++) {
                                        //     if (j > 4) {
                                        //       break;
                                        //     }
                                        //     BlocProvider.of<CharacterBoxesBloc>(context).add(
                                        //         PopulateLeftMostEmptyEvent(
                                        //             answer: useKatakana ? katakana : hiragana));
                                        //   }
                                        // }
                                        // Fill in one character
                                        BlocProvider.of<CharacterBoxesBloc>(context).add(
                                          PopulateLeftMostEmptyEvent(answer: useKatakana ? katakana : hiragana),
                                        );
                                        offsets.clear();
                                        finalResult = ["", "", "", "", ""];
                                      });
                                    },
                                    child: const Text("Hint", style: TextStyle(color: const Color.fromRGBO(255, 255, 255, 0.87))))),
                          Container(
                              margin: EdgeInsets.fromLTRB(5, 5, widget.type != "Word" ? 5 : marginHorizontal + 20, 0),
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: Size(hintSubmit, boxesOnTopSize), // Set the minimum size
                                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0), // Add padding
                                    backgroundColor: Colors.blue
                                  ),
                                  onPressed: () async {
                                    final userAnswer =
                                    BlocProvider.of<CharacterBoxesBloc>(context, listen: false).state.boxes.join();
                                    final answer = widget.type == "Word"
                                        ? (useKatakana ? katakana : hiragana)
                                        : widget.type == "Hiragana"
                                        ? hiraCharKey
                                        : kataCharKey;
                                    if (userAnswer == answer) {
                                      // increment if finished word at least once.
                                      await dbManager.incrementCount(wordIndex);
                                      setState(() {
                                        // only loads word, need to refresh characters for kana, and also wipe boxes
                                        if (widget.type == 'Word') {
                                          BlocProvider.of<SubmitCounterBloc>(context)
                                              .add(UpdateSubmitCounterEvent(newCounter: 0));
                                          int newIndex = loadWord();
                                          BlocProvider.of<WordHolderBloc>(context)
                                              .add(UpdateWordEvent(newIndex: newIndex));
                                        } else {
                                          loadKata();
                                        }
                                        BlocProvider.of<CharacterBoxesBloc>(context).add(
                                          ReInitiateBoxesEvent(newSize: widget.type == 'Word' ? hiragana.length : 1),
                                        );
                                        int prevSubmit = BlocProvider.of<SubmitCounterBloc>(context, listen: false)
                                            .state
                                            .successfulSubmit;
                                        BlocProvider.of<SubmitCounterBloc>(context)
                                            .add(UpdateSuccessCounterEvent(newSuccess: prevSubmit + 1));
                                        // show ad every 10 times prevSubmit + 1 % 10,
                                        _rightDisplay = true;
                                      });
                                      Future.delayed(Duration(seconds: 1)).then((_) async {
                                        if (widget.type == 'Word') {
                                          //route to the new word page or stay on page
                                          int checkNew = await dbManager.getCount(wordIndex);
                                          if (checkNew == 0) {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(builder: (context) => NewWord()),
                                            );
                                          } else {
                                            // if not new word, coinflip
                                            int coinflip = Random().nextInt(2);
                                            if (coinflip == 0) {
                                              BlocProvider.of<WordHolderBloc>(context)
                                                  .add(UpdateMultipleChoiceEvent(newChoice: false));
                                              setState(() {
                                                _rightDisplay = false;
                                                _wrongDisplay = false;
                                              });
                                            } else {
                                              BlocProvider.of<WordHolderBloc>(context)
                                                  .add(UpdateMultipleChoiceEvent(newChoice: true));
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) => MultipleChoiceScreen(
                                                        type: widget.type, notList: widget.notList)),
                                              );
                                            }
                                          }
                                        } else {
                                          // if not new word, coinflip
                                          int coinflip = Random().nextInt(2);
                                          if (coinflip == 0) {
                                            setState(() {
                                              _rightDisplay = false;
                                              _wrongDisplay = false;
                                            });
                                          } else {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      MultipleChoiceScreen(type: widget.type, notList: widget.notList)),
                                            );
                                          }
                                        }
                                      });
                                    } else {
                                      int prevCounter = BlocProvider.of<SubmitCounterBloc>(context, listen: false)
                                          .state
                                          .submitCounter;
                                      if (widget.type == 'Word') {
                                        setState(() {
                                          BlocProvider.of<SubmitCounterBloc>(context)
                                              .add(UpdateSubmitCounterEvent(newCounter: prevCounter + 1));
                                          _wrongDisplay = true;
                                        });

                                        Future.delayed(Duration(seconds: 1), () {
                                          setState(() {
                                            _wrongDisplay = false;
                                          });
                                        });
                                      } else {
                                        setState(() {
                                          _wrongDisplay = true;
                                        });
                                        Future.delayed(Duration(seconds: 1), () {
                                          setState(() {
                                            _wrongDisplay = false;
                                          });
                                        });
                                        BlocProvider.of<CharacterBoxesBloc>(context).add(
                                            ReInitiateBoxesEvent(newSize: widget.type == 'Word' ? hiragana.length : 1));
                                      }
                                    }
                                    // continue where we submit
                                    // do something after submit to say if wrong or not
                                    // if wrong show error screen, red borders and hint flashing
                                  },
                                  child: const Text("Submit", style: TextStyle(color: const Color.fromRGBO(255, 255, 255, 0.87)))))
                    ]),
                  ]);
                },
              )),
        ),
        // The temporary full-screen overlay
        if (_wrongDisplay)
          Positioned.fill(
            child: Material(
              color: Colors.black.withOpacity(1), // block out outside
              child: Container(
                alignment: Alignment.center,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                  Center(
                      child: Text(
                    "Wrong!",
                    style: TextStyle(
                        fontSize: statusSize, color: Color.fromRGBO(255, 255, 255, 0.87), fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  )),
                  Icon(Icons.cancel_outlined, color: Colors.red, size: 200),
                ]),
              ),
            ),
          ),
        if (_rightDisplay)
          Positioned.fill(
            child: Material(
              color: Colors.black.withOpacity(1), // block out outside
              child: Container(
                alignment: Alignment.center,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                  Center(
                      child: Text(
                    "Correct!",
                    style: TextStyle(
                        fontSize: statusSize, color: Color.fromRGBO(255, 255, 255, 0.87), fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  )),
                  Icon(Icons.check_circle_outline, color: Colors.green, size: 200),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class KanaPainter extends CustomPainter {
  final List<Offset> offsets;

  KanaPainter(this.offsets) : super();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.87)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 15.0;

    for (var i = 0; i < offsets.length; i++) {
      if (i + 1 < offsets.length && offsets[i] != const Offset(0, 0) && offsets[i + 1] != const Offset(0, 0)) {
        canvas.drawLine(offsets[i], offsets[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

List<String> newPredictions(String other) {
  switch (other) {
    case "や":
      return ["や", "ゃ", "", "", ""];
    case "ゆ":
      return ["ゆ", "ゅ", "", "", ""];
    case "よ":
      return ["よ", "ょ", "", "", ""];
    case "つ":
      return ["つ", "っ", "づ", "", ""];
    case "か":
      return ["か", "が", "", "", ""];
    case "き":
      return ["き", "ぎ", "", "", ""];
    case "く":
      return ["く", "ぐ", "", "", ""];
    case "け":
      return ["け", "げ", "", "", ""];
    case "こ":
      return ["こ", "ご", "", "", ""];
    case "さ":
      return ["さ", "ざ", "", "", ""];
    case "し":
      return ["し", "じ", "", "", ""];
    case "す":
      return ["す", "ず", "", "", ""];
    case "せ":
      return ["せ", "ぜ", "", "", ""];
    case "そ":
      return ["そ", "ぞ", "", "", ""];
    case "た":
      return ["た", "だ", "", "", ""];
    case "て":
      return ["て", "で", "", "", ""];
    case "と":
      return ["と", "ど", "", "", ""];
    case "は":
      return ["は", "ば", "ぱ", "", ""];
    case "ひ":
      return ["ひ", "び", "ぴ", "", ""];
    case "ふ":
      return ["ふ", "ぶ", "ぷ", "", ""];
    case "へ":
      return ["へ", "べ", "ぺ", "", ""];
    case "ほ":
      return ["ほ", "ぼ", "ぽ", "", ""];
    case "ヤ":
      return ["ヤ", "ャ", "", "", ""];
    case "ユ":
      return ["ユ", "ュ", "", "", ""];
    case "ヨ":
      return ["ヨ", "ョ", "", "", ""];
    case "ツ":
      return ["ツ", "ッ", "ヅ", "", ""];
    case "カ":
      return ["カ", "ガ", "", "", ""];
    case "キ":
      return ["キ", "ギ", "", "", ""];
    case "ク":
      return ["ク", "グ", "", "", ""];
    case "ケ":
      return ["ケ", "ゲ", "", "", ""];
    case "コ":
      return ["コ", "ゴ", "", "", ""];
    case "サ":
      return ["サ", "ザ", "", "", ""];
    case "シ":
      return ["シ", "ジ", "", "", ""];
    case "ス":
      return ["ス", "ズ", "", "", ""];
    case "セ":
      return ["セ", "ゼ", "", "", ""];
    case "ソ":
      return ["ソ", "ゾ", "", "", ""];
    case "タ":
      return ["タ", "ダ", "", "", ""];
    case "テ":
      return ["テ", "デ", "", "", ""];
    case "ト":
      return ["ト", "ド", "", "", ""];
    case "ハ":
      return ["ハ", "バ", "パ", "", ""];
    case "ヒ":
      return ["ヒ", "ビ", "ピ", "", ""];
    case "フ":
      return ["フ", "ブ", "プ", "", ""];
    case "ヘ":
      return ["ヘ", "ベ", "ペ", "", ""];
    case "ホ":
      return ["ホ", "ボ", "ポ", "", ""];
    default:
      return [];
  }
}
