import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../models/question.dart';

class QuestionEditScreen extends StatefulWidget {
  final String quizId;
  final String? questionId;

  const QuestionEditScreen({
    super.key,
    required this.quizId,
    this.questionId,
  });

  @override
  State<QuestionEditScreen> createState() => _QuestionEditScreenState();
}

class _QuestionEditScreenState extends State<QuestionEditScreen> {
  late TextEditingController _questionController;
  late List<TextEditingController> _optionControllers;
  late int _correctAnswerIndex;
  late TextEditingController _explanationController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.questionId != null;

    if (_isEditing) {
      final provider = Provider.of<QuizProvider>(context, listen: false);
      final quiz = provider.getQuiz(widget.quizId);
      final question = quiz?.questions.firstWhere(
        (q) => q.id == widget.questionId,
        orElse: () => throw Exception('Question not found'),
      );

      _questionController = TextEditingController(text: question?.questionText ?? '');
      _optionControllers = (question?.options ?? ['', '', '', ''])
          .map((opt) => TextEditingController(text: opt))
          .toList();
      _correctAnswerIndex = question?.correctAnswerIndex ?? 0;
      _explanationController = TextEditingController(text: question?.explanation ?? '');
    } else {
      _questionController = TextEditingController();
      _optionControllers = List.generate(
        4,
        (_) => TextEditingController(),
      );
      _correctAnswerIndex = 0;
      _explanationController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    _explanationController.dispose();
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() {
        _optionControllers.removeAt(index);
        if (_correctAnswerIndex >= _optionControllers.length) {
          _correctAnswerIndex = _optionControllers.length - 1;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isEditing ? Icons.edit : Icons.add_circle_outline,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(_isEditing ? 'Edit Question' : 'New Question'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Question Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                            Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.help_outline,
                                color: Theme.of(context).colorScheme.primary,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Question',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _questionController,
                            decoration: InputDecoration(
                              hintText: 'Enter your question...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.all(16),
                            ),
                            maxLines: 3,
                            autofocus: !_isEditing,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Options Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
                            Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.list_alt,
                                    color: Theme.of(context).colorScheme.secondary,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Options',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.secondary,
                                        ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: _addOption,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Option'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...List.generate(_optionControllers.length, (index) {
                            final isCorrect = index == _correctAnswerIndex;
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: Duration(milliseconds: 200 + (index * 100)),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 10 * (1 - value)),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        gradient: isCorrect
                                            ? LinearGradient(
                                                colors: [
                                                  Colors.green.shade50,
                                                  Colors.green.shade100.withOpacity(0.5),
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              )
                                            : null,
                                        color: isCorrect ? null : Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isCorrect
                                              ? Colors.green
                                              : Colors.grey.shade300,
                                          width: isCorrect ? 2 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _correctAnswerIndex = index;
                                              });
                                            },
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                gradient: isCorrect
                                                    ? LinearGradient(
                                                        colors: [
                                                          Colors.green.shade600,
                                                          Colors.green.shade800,
                                                        ],
                                                      )
                                                    : null,
                                                color: isCorrect ? null : Colors.grey.shade300,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isCorrect
                                                      ? Colors.green.shade800
                                                      : Colors.grey.shade400,
                                                  width: 2,
                                                ),
                                              ),
                                              child: isCorrect
                                                  ? const Icon(
                                                      Icons.check,
                                                      color: Colors.white,
                                                      size: 18,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextField(
                                              controller: _optionControllers[index],
                                              decoration: InputDecoration(
                                                hintText: 'Option ${String.fromCharCode(65 + index)}',
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                filled: true,
                                                fillColor: Colors.white,
                                                contentPadding: const EdgeInsets.all(12),
                                                suffixIcon: _optionControllers.length > 2
                                                    ? IconButton(
                                                        icon: const Icon(Icons.delete_outline),
                                                        color: Colors.red,
                                                        onPressed: () => _removeOption(index),
                                                      )
                                                    : null,
                                              ),
                                              style: TextStyle(
                                                fontWeight: isCorrect
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Explanation Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade50,
                            Colors.blue.shade100.withOpacity(0.3),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.blue.shade300.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: Colors.blue[700],
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Explanation (optional)',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[900],
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _explanationController,
                            decoration: InputDecoration(
                              hintText: 'Explain why this is the correct answer...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.all(16),
                            ),
                            maxLines: 4,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _saveQuestion,
                      icon: Icon(_isEditing ? Icons.save : Icons.add_circle),
                      label: Text(_isEditing ? 'Save Changes' : 'Create Question'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _saveQuestion() {
    final questionText = _questionController.text.trim();
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((opt) => opt.isNotEmpty)
        .toList();

    if (questionText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a question')),
      );
      return;
    }

    if (options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide at least 2 options')),
      );
      return;
    }

    if (_correctAnswerIndex >= options.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid correct answer')),
      );
      return;
    }

    final provider = Provider.of<QuizProvider>(context, listen: false);
    final explanation = _explanationController.text.trim().isEmpty
        ? null
        : _explanationController.text.trim();

    if (_isEditing && widget.questionId != null) {
      provider.updateQuestion(
        widget.quizId,
        widget.questionId!,
        questionText,
        options,
        _correctAnswerIndex,
        explanation: explanation,
      );
    } else {
      provider.addQuestion(
        widget.quizId,
        questionText,
        options,
        _correctAnswerIndex,
        explanation: explanation,
      );
    }

    Navigator.pop(context);
  }
}

