import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/deck.dart';
import '../models/flashcard.dart';
import 'package:uuid/uuid.dart';

class FlashcardProvider with ChangeNotifier {
  final List<Deck> _decks = [];
  final Uuid _uuid = const Uuid();
  static const String _storageKey = 'flashcards_data';
  bool _isLoading = true;

  List<Deck> get decks => List.unmodifiable(_decks);
  bool get isLoading => _isLoading;

  FlashcardProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadDecks();
    _isLoading = false;
    notifyListeners();
  }

  // Load decks from local storage
  Future<void> _loadDecks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      debugPrint('Loading flashcards from storage: ${jsonString != null ? "found data" : "no data"}');
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _decks.clear();
        _decks.addAll(
          jsonList.map((json) => Deck.fromJson(json as Map<String, dynamic>)),
        );
        debugPrint('Loaded ${_decks.length} decks with ${_decks.fold(0, (sum, deck) => sum + deck.flashcards.length)} flashcards');
      }
    } catch (e) {
      debugPrint('Error loading flashcards: $e');
    }
  }

  // Save decks to local storage
  Future<void> _saveDecks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _decks.map((deck) => deck.toJson()).toList();
      final jsonString = json.encode(jsonList);
      final saved = await prefs.setString(_storageKey, jsonString);
      debugPrint('Saved ${_decks.length} decks with ${_decks.fold(0, (sum, deck) => sum + deck.flashcards.length)} flashcards. Success: $saved');
    } catch (e) {
      debugPrint('Error saving flashcards: $e');
    }
  }

  // Add a new deck
  Future<void> addDeck(String name, {String? description}) async {
    final deck = Deck(
      id: _uuid.v4(),
      name: name,
      description: description,
    );
    _decks.add(deck);
    notifyListeners();
    await _saveDecks();
  }

  // Update a deck
  Future<void> updateDeck(String deckId, String name, {String? description}) async {
    final index = _decks.indexWhere((d) => d.id == deckId);
    if (index != -1) {
      _decks[index] = _decks[index].copyWith(
        name: name,
        description: description,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveDecks();
    }
  }

  // Delete a deck
  Future<void> deleteDeck(String deckId) async {
    _decks.removeWhere((d) => d.id == deckId);
    notifyListeners();
    await _saveDecks();
  }

  // Get a deck by ID
  Deck? getDeck(String deckId) {
    try {
      return _decks.firstWhere((d) => d.id == deckId);
    } catch (e) {
      return null;
    }
  }

  // Add a flashcard to a deck
  Future<void> addFlashcard(String deckId, String front, String back) async {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);
    if (deckIndex != -1) {
      final flashcard = Flashcard(
        id: _uuid.v4(),
        front: front,
        back: back,
      );
      _decks[deckIndex].flashcards.add(flashcard);
      _decks[deckIndex] = _decks[deckIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveDecks();
    }
  }

  // Update a flashcard
  Future<void> updateFlashcard(String deckId, String flashcardId, String front, String back) async {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);
    if (deckIndex != -1) {
      final cardIndex = _decks[deckIndex].flashcards.indexWhere((f) => f.id == flashcardId);
      if (cardIndex != -1) {
        _decks[deckIndex].flashcards[cardIndex] = _decks[deckIndex].flashcards[cardIndex].copyWith(
          front: front,
          back: back,
        );
        _decks[deckIndex] = _decks[deckIndex].copyWith(
          updatedAt: DateTime.now(),
        );
        notifyListeners();
        await _saveDecks();
      }
    }
  }

  // Delete a flashcard
  Future<void> deleteFlashcard(String deckId, String flashcardId) async {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);
    if (deckIndex != -1) {
      _decks[deckIndex].flashcards.removeWhere((f) => f.id == flashcardId);
      _decks[deckIndex] = _decks[deckIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveDecks();
    }
  }

  // Mark a flashcard as reviewed
  Future<void> markFlashcardReviewed(String deckId, String flashcardId) async {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);
    if (deckIndex != -1) {
      final cardIndex = _decks[deckIndex].flashcards.indexWhere((f) => f.id == flashcardId);
      if (cardIndex != -1) {
        final card = _decks[deckIndex].flashcards[cardIndex];
        _decks[deckIndex].flashcards[cardIndex] = card.copyWith(
          timesReviewed: card.timesReviewed + 1,
          lastReviewed: DateTime.now(),
        );
        _decks[deckIndex] = _decks[deckIndex].copyWith(
          totalReviewed: _decks[deckIndex].totalReviewed + 1,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
        await _saveDecks();
      }
    }
  }

  // Shuffle flashcards in a deck
  Future<void> shuffleDeck(String deckId) async {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);
    if (deckIndex != -1) {
      _decks[deckIndex].flashcards.shuffle();
      _decks[deckIndex] = _decks[deckIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveDecks();
    }
  }

  // Public method to reload data from storage
  Future<void> reload() async {
    _isLoading = true;
    notifyListeners();
    await _loadDecks();
    _isLoading = false;
    notifyListeners();
  }

  // Public method to verify data is saved
  Future<bool> verifySave() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString == null) return _decks.isEmpty;
      
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.length == _decks.length;
    } catch (e) {
      debugPrint('Error verifying save: $e');
      return false;
    }
  }
}

