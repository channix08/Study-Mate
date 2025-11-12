import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import 'package:uuid/uuid.dart';

class NotesProvider with ChangeNotifier {
  static const String _boxName = 'notes';
  Box? _box;
  bool _isLoading = true;
  final Uuid _uuid = const Uuid();

  List<Note> get notes {
    if (_box == null) return [];
    final notesList = <Note>[];
    for (var key in _box!.keys) {
      final noteJson = _box!.get(key);
      if (noteJson != null) {
        try {
          final note = Note.fromJson(Map<String, dynamic>.from(noteJson));
          notesList.add(note);
        } catch (e) {
          debugPrint('Error parsing note: $e');
        }
      }
    }
    return notesList;
  }

  bool get isLoading => _isLoading;

  NotesProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      _box = await Hive.openBox(_boxName);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing notes: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNote({
    required String title,
    required String content,
    String subject = '',
    List<String> tags = const [],
    bool isPinned = false,
    bool isFavorite = false,
  }) async {
    if (_box == null) {
      await _initialize();
    }

    final note = Note(
      id: _uuid.v4(),
      title: title,
      content: content,
      subject: subject,
      tags: List.from(tags),
      isPinned: isPinned,
      isFavorite: isFavorite,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _box!.put(note.id, note.toJson());
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    if (_box == null) {
      await _initialize();
    }

    final updatedNote = note.copyWith(
      updatedAt: DateTime.now(),
    );

    await _box!.put(note.id, updatedNote.toJson());
    notifyListeners();
  }

  Future<void> deleteNote(String noteId) async {
    if (_box == null) {
      await _initialize();
    }

    await _box!.delete(noteId);
    notifyListeners();
  }

  Future<void> togglePin(String noteId) async {
    if (_box == null) {
      await _initialize();
    }

    final noteJson = _box!.get(noteId);
    if (noteJson != null) {
      try {
        final note = Note.fromJson(Map<String, dynamic>.from(noteJson));
        final updatedNote = note.copyWith(
          isPinned: !note.isPinned,
          updatedAt: DateTime.now(),
        );
        await _box!.put(noteId, updatedNote.toJson());
        notifyListeners();
      } catch (e) {
        debugPrint('Error toggling pin: $e');
      }
    }
  }

  Future<void> toggleFavorite(String noteId) async {
    if (_box == null) {
      await _initialize();
    }

    final noteJson = _box!.get(noteId);
    if (noteJson != null) {
      try {
        final note = Note.fromJson(Map<String, dynamic>.from(noteJson));
        final updatedNote = note.copyWith(
          isFavorite: !note.isFavorite,
          updatedAt: DateTime.now(),
        );
        await _box!.put(noteId, updatedNote.toJson());
        notifyListeners();
      } catch (e) {
        debugPrint('Error toggling favorite: $e');
      }
    }
  }

  Note? getNote(String noteId) {
    if (_box == null) return null;
    final noteJson = _box!.get(noteId);
    if (noteJson != null) {
      try {
        return Note.fromJson(Map<String, dynamic>.from(noteJson));
      } catch (e) {
        debugPrint('Error getting note: $e');
        return null;
      }
    }
    return null;
  }

  List<Note> searchNotes(String query) {
    if (query.isEmpty) return notes;
    
    final lowerQuery = query.toLowerCase();
    return notes.where((note) {
      return note.title.toLowerCase().contains(lowerQuery) ||
          note.content.toLowerCase().contains(lowerQuery) ||
          note.subject.toLowerCase().contains(lowerQuery) ||
          note.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  List<Note> filterBySubject(String subject) {
    if (subject.isEmpty) return notes;
    return notes.where((note) => note.subject == subject).toList();
  }

  List<Note> filterByTag(String tag) {
    if (tag.isEmpty) return notes;
    return notes.where((note) => note.tags.contains(tag)).toList();
  }

  List<Note> getPinnedNotes() {
    return notes.where((note) => note.isPinned).toList();
  }

  List<Note> getFavoriteNotes() {
    return notes.where((note) => note.isFavorite).toList();
  }

  List<String> getAllSubjects() {
    final subjects = notes.map((note) => note.subject).where((s) => s.isNotEmpty).toSet();
    return subjects.toList()..sort();
  }

  List<String> getAllTags() {
    final tags = <String>{};
    for (final note in notes) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  List<Note> getSortedNotes({bool sortByPinned = true, bool sortByDate = true}) {
    List<Note> sorted = List.from(notes);
    
    if (sortByPinned) {
      sorted.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return 0;
      });
    }
    
    if (sortByDate) {
      sorted.sort((a, b) {
        if (a.isPinned && b.isPinned) {
          return b.updatedAt.compareTo(a.updatedAt);
        }
        if (!a.isPinned && !b.isPinned) {
          return b.updatedAt.compareTo(a.updatedAt);
        }
        return 0;
      });
    }
    
    return sorted;
  }
}

