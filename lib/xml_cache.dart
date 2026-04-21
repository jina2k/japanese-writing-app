import 'package:flutter/services.dart' show rootBundle;
import 'package:xml/xml.dart' as xml;

class XMLDataManager {
  static final XMLDataManager _instance = XMLDataManager._internal();
  List<xml.XmlElement>? _entries;

  factory XMLDataManager() {
    return _instance;
  }

  XMLDataManager._internal();

  Future<void> loadXMLData(String assetPath) async {
    if (_entries == null) {
      final fileContents = await rootBundle.loadString(assetPath);
      final document = xml.XmlDocument.parse(fileContents);
      _entries = document.findAllElements('entry').toList();
    }
  }

  List<xml.XmlElement>? get entries => _entries;

  xml.XmlElement? getNthEntry(int n) {
    if (_entries != null && n >= 0 && n < _entries!.length) {
      return _entries![n];
    }
    return null;
  }

  Map<String, List<String>> getChildElementsValues(xml.XmlElement? entry) {
    Map<String, List<String>> values = {};
    entry?.children.whereType<xml.XmlElement>().forEach((element) {
      String key = element.name.toString();
      if (!values.containsKey(key)) {
        values[key] = [];
      }
      values[key]!.add(element.innerText);  // Collect all occurrences
    });
    return values;
  }
}