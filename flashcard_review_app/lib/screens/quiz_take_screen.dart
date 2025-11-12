import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../models/quiz.dart';
import '../models/question.dart';
import 'quiz_results_screen.dart';

class QuizTakeScreen extends StatefulWidget {
  final String? quizId;
  final List<String>? quizIds;
  final bool shuffleQuestions;
  final int? timerMinutes;

  const QuizTakeScreen({
    super.key,
    this.quizId,
    this.quizIds,
    this.shuffleQuestions = false,
    this.timerMinutes,
  }) : assert(quizId != null || quizIds != null, 'Either quizId or quizIds must be provided');

  @override
  State<QuizTakeScreen> createState() => _QuizTakeScreenState();
}

class _QuizTakeScreenState extends State<QuizTakeScreen> {
  int _currentQuestionIndex = 0;
  Map<String, int> _answers = {}; // questionId -> selectedOptionIndex
  List<Question> _questions = [];
  bool _isShuffled = false;
  int? _remainingSeconds;
  DateTime? _startTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    if (widget.timerMinutes != null) {
      _remainingSeconds = widget.timerMinutes! * 60;
      _startTime = DateTime.now();
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds != null && _remainingSeconds! > 0) {
        setState(() {
          _remainingSeconds = _remainingSeconds! - 1;
        });
      } else {
        _timer?.cancel();
        if (_remainingSeconds == 0) {
          _autoSubmitQuiz();
        }
      }
    });
  }

  void _autoSubmitQuiz() {
    _timer?.cancel();
    _submitQuiz();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _loadQuestions() {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    List<Question> allQuestions = [];
    
    if (widget.quizIds != null && widget.quizIds!.isNotEmpty) {
      // Multiple quizzes
      for (final quizId in widget.quizIds!) {
        final quiz = provider.getQuiz(quizId);
        if (quiz != null) {
          allQuestions.addAll(quiz.questions);
        }
      }
    } else if (widget.quizId != null) {
      // Single quiz
      final quiz = provider.getQuiz(widget.quizId!);
      if (quiz != null) {
        allQuestions = quiz.questions;
      }
    }
    
    _questions = allQuestions;
    if (widget.shuffleQuestions && _questions.isNotEmpty) {
      _questions.shuffle();
      _isShuffled = true;
    }
  }
  
  String _getQuizName() {
    final provider = Provider.of<QuizProvider>(context, listen: false);
    if (widget.quizIds != null && widget.quizIds!.isNotEmpty) {
      if (widget.quizIds!.length == 1) {
        final quiz = provider.getQuiz(widget.quizIds!.first);
        return quiz?.title ?? 'Quiz';
      }
      return '${widget.quizIds!.length} Quizzes';
    } else if (widget.quizId != null) {
      final quiz = provider.getQuiz(widget.quizId!);
      return quiz?.title ?? 'Quiz';
    }
    return 'Quiz';
  }

  void _selectAnswer(int optionIndex) {
    setState(() {
      _answers[_questions[_currentQuestionIndex].id] = optionIndex;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _submitQuiz() {
    _timer?.cancel();
    
    final provider = Provider.of<QuizProvider>(context, listen: false);
    int score = 0;

    for (var question in _questions) {
      final selectedIndex = _answers[question.id];
      if (selectedIndex != null && selectedIndex == question.correctAnswerIndex) {
        score++;
      }
    }

    // Calculate time taken
    int? timeTakenSeconds;
    if (_startTime != null) {
      final endTime = DateTime.now();
      timeTakenSeconds = endTime.difference(_startTime!).inSeconds;
    }

    // Save attempt to the first quiz (or primary quiz if single)
    final primaryQuizId = widget.quizIds != null && widget.quizIds!.isNotEmpty
        ? widget.quizIds!.first
        : widget.quizId;
    
    if (primaryQuizId != null) {
      provider.addQuizAttempt(
        primaryQuizId,
        score,
        _questions.length,
        _answers,
        timeTakenSeconds: timeTakenSeconds,
      );
    }

    // Navigate to results
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultsScreen(
          quizId: primaryQuizId ?? '',
          score: score,
          totalQuestions: _questions.length,
          answers: _answers,
          questions: _questions,
          timeTakenSeconds: timeTakenSeconds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, provider, child) {
        if (_questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Take Quiz'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: const Center(child: Text('No questions available')),
          );
        }

        final question = _questions[_currentQuestionIndex];
        final quizName = _getQuizName();
        final selectedIndex = _answers[question.id];
        final progress = (_currentQuestionIndex + 1) / _questions.length;
        final answeredCount = _answers.length;
        final allAnswered = _answers.length == _questions.length;

        return Scaffold(
          appBar: AppBar(
            title: Text('Quiz: $quizName'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            actions: [
              if (_remainingSeconds != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _remainingSeconds! <= 60
                          ? Colors.red
                          : _remainingSeconds! <= 180
                              ? Colors.orange
                              : Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer,
                          size: 18,
                          color: _remainingSeconds! <= 60
                              ? Colors.white
                              : Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(_remainingSeconds!),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _remainingSeconds! <= 60
                                ? Colors.white
                                : Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_isShuffled)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.shuffle,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: progress,
                minHeight: 4,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      'Answered: $answeredCount/${_questions.length}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              // Question
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          question.questionText,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Select an answer:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ...List.generate(question.options.length, (index) {
                        final isSelected = selectedIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _selectAnswer(index),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.secondaryContainer
                                    : Theme.of(context).colorScheme.surface,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.secondary
                                      : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? Theme.of(context).colorScheme.secondary
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).colorScheme.secondary
                                            : Colors.grey.shade400,
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      question.options[index],
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isSelected
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSecondaryContainer
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _currentQuestionIndex > 0 ? _previousQuestion : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _currentQuestionIndex < _questions.length - 1
                          ? _nextQuestion
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                    ),
                    ElevatedButton.icon(
                      onPressed: allAnswered ? _submitQuiz : null,
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Submit Quiz'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

