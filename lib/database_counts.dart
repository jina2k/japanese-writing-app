import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:async';
import 'dart:io';

class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();
  static Database? _database;

  factory DatabaseManager() {
    return _instance;
  }

  DatabaseManager._internal();

  Future<Database> get database async {
    _database ??= await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = '${directory.path}words.db';
    var wordsDatabase = await openDatabase(path, version: 1, onCreate: _createDb);
    return wordsDatabase;
  }

  //time to indicate recently used, count for number of times seen
  Future<void> _createDb(Database db, int version) async {
    await db.execute('CREATE TABLE IF NOT EXISTS words (word_number INTEGER PRIMARY KEY, count INTEGER, timestamp INTEGER DEFAULT 0)');
    for (int i = 1; i <= 800; i++) {
      await db.insert('words', {'word_number': i, 'count': 0});
    }
  }

  // Method to get the count of a specific word_number
  Future<int> getCount(int wordNumber) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT count FROM words WHERE word_number = ?',
      [wordNumber],
    );

    if (result.isNotEmpty && result.first['count'] != null) {
      return result.first['count'] as int;
    } else {
      return 0; // or throw an exception if the word_number does not exist
    }
  }

  Future<void> incrementCount(int wordNumber) async {
    final db = await database;

    await db.rawUpdate(
      'UPDATE words SET count = count + 1 WHERE word_number = ?',
      [wordNumber],
    );
  }

// Add other database operations (CRUD) here
}
