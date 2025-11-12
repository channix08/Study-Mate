import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/quiz.dart';
import '../models/question.dart';
import 'package:uuid/uuid.dart';

class QuizProvider with ChangeNotifier {
  final List<Quiz> _quizzes = [];
  final Uuid _uuid = const Uuid();
  static const String _storageKey = 'quizzes_data';
  bool _isLoading = true;

  List<Quiz> get quizzes => List.unmodifiable(_quizzes);
  bool get isLoading => _isLoading;

  QuizProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadQuizzes();
    _isLoading = false;
    notifyListeners();
  }

  // Load quizzes from local storage
  Future<void> _loadQuizzes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      debugPrint('Loading quizzes from storage: ${jsonString != null ? "found data" : "no data"}');
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _quizzes.clear();
        _quizzes.addAll(
          jsonList.map((json) => Quiz.fromJson(json as Map<String, dynamic>)),
        );
        debugPrint('Loaded ${_quizzes.length} quizzes with ${_quizzes.fold(0, (sum, quiz) => sum + quiz.questions.length)} questions');
      }
    } catch (e) {
      debugPrint('Error loading quizzes: $e');
    }
  }

  // Save quizzes to local storage
  Future<void> _saveQuizzes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _quizzes.map((quiz) => quiz.toJson()).toList();
      final jsonString = json.encode(jsonList);
      final saved = await prefs.setString(_storageKey, jsonString);
      debugPrint('Saved ${_quizzes.length} quizzes with ${_quizzes.fold(0, (sum, quiz) => sum + quiz.questions.length)} questions. Success: $saved');
    } catch (e) {
      debugPrint('Error saving quizzes: $e');
    }
  }

  // Add a new quiz
  Future<void> addQuiz(String title, {String? description}) async {
    final quiz = Quiz(
      id: _uuid.v4(),
      title: title,
      description: description,
    );
    _quizzes.add(quiz);
    notifyListeners();
    await _saveQuizzes();
  }

  // Update a quiz
  Future<void> updateQuiz(String quizId, String title, {String? description}) async {
    final index = _quizzes.indexWhere((q) => q.id == quizId);
    if (index != -1) {
      _quizzes[index] = _quizzes[index].copyWith(
        title: title,
        description: description,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveQuizzes();
    }
  }

  // Delete a quiz
  Future<void> deleteQuiz(String quizId) async {
    _quizzes.removeWhere((q) => q.id == quizId);
    notifyListeners();
    await _saveQuizzes();
  }

  // Get a quiz by ID
  Quiz? getQuiz(String quizId) {
    try {
      return _quizzes.firstWhere((q) => q.id == quizId);
    } catch (e) {
      return null;
    }
  }

  // Add a question to a quiz
  Future<void> addQuestion(
    String quizId,
    String questionText,
    List<String> options,
    int correctAnswerIndex, {
    String? explanation,
  }) async {
    final quizIndex = _quizzes.indexWhere((q) => q.id == quizId);
    if (quizIndex != -1) {
      final question = Question(
        id: _uuid.v4(),
        questionText: questionText,
        options: options,
        correctAnswerIndex: correctAnswerIndex,
        explanation: explanation,
      );
      _quizzes[quizIndex].questions.add(question);
      _quizzes[quizIndex] = _quizzes[quizIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveQuizzes();
    }
  }

  // Update a question
  Future<void> updateQuestion(
    String quizId,
    String questionId,
    String questionText,
    List<String> options,
    int correctAnswerIndex, {
    String? explanation,
  }) async {
    final quizIndex = _quizzes.indexWhere((q) => q.id == quizId);
    if (quizIndex != -1) {
      final questionIndex = _quizzes[quizIndex].questions.indexWhere(
        (q) => q.id == questionId,
      );
      if (questionIndex != -1) {
        _quizzes[quizIndex].questions[questionIndex] =
            _quizzes[quizIndex].questions[questionIndex].copyWith(
          questionText: questionText,
          options: options,
          correctAnswerIndex: correctAnswerIndex,
          explanation: explanation,
        );
        _quizzes[quizIndex] = _quizzes[quizIndex].copyWith(
          updatedAt: DateTime.now(),
        );
        notifyListeners();
        await _saveQuizzes();
      }
    }
  }

  // Delete a question
  Future<void> deleteQuestion(String quizId, String questionId) async {
    final quizIndex = _quizzes.indexWhere((q) => q.id == quizId);
    if (quizIndex != -1) {
      _quizzes[quizIndex].questions.removeWhere((q) => q.id == questionId);
      _quizzes[quizIndex] = _quizzes[quizIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveQuizzes();
    }
  }

  // Add a quiz attempt (result)
  Future<void> addQuizAttempt(
    String quizId,
    int score,
    int totalQuestions,
    Map<String, int> answers, {
    int? timeTakenSeconds,
  }) async {
    final quizIndex = _quizzes.indexWhere((q) => q.id == quizId);
    if (quizIndex != -1) {
      final attempt = QuizAttempt(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        score: score,
        totalQuestions: totalQuestions,
        answers: answers,
        timeTakenSeconds: timeTakenSeconds,
      );
      _quizzes[quizIndex].attempts.add(attempt);
      _quizzes[quizIndex] = _quizzes[quizIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      await _saveQuizzes();
    }
  }

  // Shuffle questions in a quiz
  void shuffleQuiz(String quizId) {
    final quizIndex = _quizzes.indexWhere((q) => q.id == quizId);
    if (quizIndex != -1) {
      _quizzes[quizIndex].questions.shuffle();
      _quizzes[quizIndex] = _quizzes[quizIndex].copyWith(
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // Public method to reload data from storage
  Future<void> reload() async {
    _isLoading = true;
    notifyListeners();
    await _loadQuizzes();
    _isLoading = false;
    notifyListeners();
  }

  // Public method to verify data is saved
  Future<bool> verifySave() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString == null) return _quizzes.isEmpty;
      
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.length == _quizzes.length;
    } catch (e) {
      debugPrint('Error verifying save: $e');
      return false;
    }
  }
}

