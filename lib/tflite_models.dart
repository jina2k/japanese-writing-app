import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteModelManager {
  Interpreter? _hiraLabel;
  Interpreter? _hiraA;
  Interpreter? _hiraB;
  Interpreter? _hiraC;

  Interpreter? _kataLabel;
  Interpreter? _kataA;
  Interpreter? _kataB;
  Interpreter? _kataC;
  Interpreter? _kataD;

  final modelManager = DigitalInkRecognizerModelManager();
  final DigitalInkRecognizer _googleAI = DigitalInkRecognizer(languageCode: 'ja');

  static final TFLiteModelManager _instance = TFLiteModelManager._internal();

  factory TFLiteModelManager() {
    return _instance;
  }

  TFLiteModelManager._internal();

  Future<void> loadModel() async {
    bool response = await modelManager.isModelDownloaded('ja');
    if (!response) {
      response = await modelManager.downloadModel('ja');
    }

    // default for now, this is hiragana
    _hiraLabel ??= await Interpreter.fromAsset('assets/hiragana/hira_label_model.tflite');
    _hiraA ??= await Interpreter.fromAsset('assets/hiragana/hiraA_model.tflite');
    _hiraB ??= await Interpreter.fromAsset('assets/hiragana/hiraB_model.tflite');
    _hiraC ??= await Interpreter.fromAsset('assets/hiragana/hiraC_model.tflite');

    _kataLabel ??= await Interpreter.fromAsset('assets/katakana/kata_label_model.tflite');
    _kataA ??= await Interpreter.fromAsset('assets/katakana/kataA_model.tflite');
    _kataB ??= await Interpreter.fromAsset('assets/katakana/kataB_model.tflite');
    _kataC ??= await Interpreter.fromAsset('assets/katakana/kataC_model.tflite');
    _kataD ??= await Interpreter.fromAsset('assets/katakana/kataD_model.tflite');
  }

  Interpreter get hiraLabel {
    if (_hiraLabel == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _hiraLabel!;
  }
  Interpreter get hiraA {
    if (_hiraA == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _hiraA!;
  }
  Interpreter get hiraB {
    if (_hiraB == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _hiraB!;
  }
  Interpreter get hiraC {
    if (_hiraC == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _hiraC!;
  }

  Interpreter get kataLabel {
    if (_kataLabel == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _kataLabel!;
  }
  Interpreter get kataA {
    if (_kataA == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _kataA!;
  }
  Interpreter get kataB {
    if (_kataB == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _kataB!;
  }
  Interpreter get kataC {
    if (_kataC == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _kataC!;
  }
  Interpreter get kataD {
    if (_kataD == null) {
      throw Exception('Interpreter is not initialized. Call loadModel() first.');
    }
    return _kataD!;
  }
  DigitalInkRecognizer get googleAI {
    return _googleAI;
  }

  // disposes automatically when user exits app.
}
