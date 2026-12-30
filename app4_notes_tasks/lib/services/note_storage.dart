import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NoteStorage {
  static const String storageKey = 'saved_notes';

  Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedData = prefs.getString(storageKey);

    if (savedData == null) {
      return [];
    }

    final List decodedData = jsonDecode(savedData);

    return decodedData
        .map((item) => Note.fromJson(item))
        .toList();
  }

  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(
      notes.map((note) => note.toJson()).toList(),
    );

    await prefs.setString(storageKey, encodedData);
  }
}
