import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import 'deck_detail_screen.dart';
import '../widgets/flip_card_widget.dart';

class StudyScreen extends StatefulWidget {
  final String? deckId;
  final List<String>? deckIds;
  final bool shuffleCards;

  const StudyScreen({
    super.key,
    this.deckId,
    this.deckIds,
    this.shuffleCards = false,
  }) : assert(deckId != null || deckIds != null, 'Either deckId or deckIds must be provided');

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;
  late bool _isShuffled;
  List<int> _originalOrder = [];
  List<int> _shuffledOrder = [];
  final Set<String> _reviewedInSession = {}; // Track reviewed cards in this session
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _isShuffled = widget.shuffleCards; // Use the shuffle preference from dialog
    _initializeOrder();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _initializeOrder() {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    List<dynamic> allFlashcards = [];
    
    if (widget.deckIds != null && widget.deckIds!.isNotEmpty) {
      // Multiple decks
      for (final deckId in widget.deckIds!) {
        final deck = provider.getDeck(deckId);
        if (deck != null) {
          allFlashcards.addAll(deck.flashcards);
        }
      }
    } else if (widget.deckId != null) {
      // Single deck
      final deck = provider.getDeck(widget.deckId!);
      if (deck != null) {
        allFlashcards = deck.flashcards;
      }
    }
    
    if (allFlashcards.isNotEmpty) {
      _originalOrder = List.generate(allFlashcards.length, (index) => index);
      _shuffledOrder = List.from(_originalOrder)..shuffle();
    }
  }
  
  List<dynamic> _getAllFlashcards() {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    List<dynamic> allFlashcards = [];
    
    if (widget.deckIds != null && widget.deckIds!.isNotEmpty) {
      // Multiple decks
      for (final deckId in widget.deckIds!) {
        final deck = provider.getDeck(deckId);
        if (deck != null) {
          allFlashcards.addAll(deck.flashcards);
        }
      }
    } else if (widget.deckId != null) {
      // Single deck
      final deck = provider.getDeck(widget.deckId!);
      if (deck != null) {
        allFlashcards = deck.flashcards;
      }
    }
    
    return allFlashcards;
  }
  
  String _getDeckName() {
    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    if (widget.deckIds != null && widget.deckIds!.isNotEmpty) {
      if (widget.deckIds!.length == 1) {
        final deck = provider.getDeck(widget.deckIds!.first);
        return deck?.name ?? 'Study';
      }
      return '${widget.deckIds!.length} Decks';
    } else if (widget.deckId != null) {
      final deck = provider.getDeck(widget.deckId!);
      return deck?.name ?? 'Study';
    }
    return 'Study';
  }

  List<int> get _currentOrder => _isShuffled ? _shuffledOrder : _originalOrder;

  int get _actualIndex => _currentOrder[_currentIndex];

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardProvider>(
      builder: (context, provider, child) {
        final allFlashcards = _getAllFlashcards();
        final deckName = _getDeckName();
        
        if (allFlashcards.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Study'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: const Center(child: Text('No flashcards to study')),
          );
        }

        final totalCards = allFlashcards.length;
        
        // Show completion screen if we've gone past the last card
        if (_currentIndex >= totalCards) {
          return _buildCompletionScreen(context, totalCards, deckName);
        }

        final flashcard = allFlashcards[_actualIndex];
        final progress = ((_currentIndex + 1) / totalCards).clamp(0.0, 1.0);
        final isLastCard = _currentIndex >= totalCards - 1;
        final isLastCardReviewed = isLastCard && _reviewedInSession.contains(flashcard.id);

        return Scaffold(
          appBar: AppBar(
            title: Text('Study: $deckName'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            actions: [
              // Show shuffle status (read-only indicator)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isShuffled ? Icons.shuffle : Icons.sort,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isShuffled ? 'Shuffled' : 'In Order',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Progress bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card ${_currentIndex + 1} of $totalCards',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${((progress * 100).clamp(0.0, 100.0)).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              // Flashcard with swipe navigation
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                      _isFlipped = false;
                    });
                  },
                  itemCount: totalCards,
                  itemBuilder: (context, index) {
                    final cardIndex = _currentOrder[index];
                    final card = allFlashcards[cardIndex];
                    final cardIsFlipped = index == _currentIndex ? _isFlipped : false;
                    
                    return Center(
                      child: FlipCardWidget(
                        frontText: card.front,
                        backText: card.back,
                        isFlipped: cardIsFlipped && index == _currentIndex,
                        onFlip: () {
                          if (index == _currentIndex) {
                            setState(() {
                              final wasFlipped = _isFlipped;
                              _isFlipped = !_isFlipped;
                              
                              // Automatically mark as reviewed when flipped to show answer
                              if (!wasFlipped && _isFlipped && !_reviewedInSession.contains(card.id)) {
                                _reviewedInSession.add(card.id);
                                // Find which deck this flashcard belongs to
                                if (widget.deckIds != null && widget.deckIds!.isNotEmpty) {
                                  for (final deckId in widget.deckIds!) {
                                    final deck = provider.getDeck(deckId);
                                    if (deck != null && deck.flashcards.any((f) => f.id == card.id)) {
                                      provider.markFlashcardReviewed(deckId, card.id);
                                      break;
                                    }
                                  }
                                } else if (widget.deckId != null) {
                                  provider.markFlashcardReviewed(widget.deckId!, card.id);
                                }
                              }
                            });
                          }
                        },
                      ),
                    );
                  },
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
                      onPressed: _currentIndex > 0
                          ? () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    if (isLastCard && isLastCardReviewed)
                      ElevatedButton.icon(
                        onPressed: _showCompletionScreen,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Complete Study'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: _currentIndex < totalCards - 1
                            ? () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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

  void _nextCard() {
    if (_currentIndex < _currentOrder.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showCompletionScreen() {
    setState(() {
      _currentIndex = _currentOrder.length; // Move past last card to trigger completion screen
    });
  }

  void _restartStudy() {
    setState(() {
      _currentIndex = 0;
      _isFlipped = false;
      _reviewedInSession.clear();
      // Reinitialize order
      _initializeOrder();
    });
  }

  Widget _buildCompletionScreen(BuildContext context, int totalCards, String deckName) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Study: $deckName'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 24),
              Text(
                'Study Complete!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'You\'ve reviewed all $totalCards flashcards',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: _restartStudy,
                icon: const Icon(Icons.refresh),
                label: const Text('Review Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  if (widget.deckIds != null && widget.deckIds!.length > 1) {
                    // Multiple decks - go back to home screen
                    Navigator.popUntil(context, (route) => route.isFirst);
                  } else {
                    // Single deck - go to deck detail screen
                    final deckId = widget.deckIds != null && widget.deckIds!.isNotEmpty
                        ? widget.deckIds!.first
                        : widget.deckId;
                    if (deckId != null) {
                      // Pop back to the deck detail screen (it should still be in the stack)
                      // Since StudyScreen was pushed on top of DeckDetail, we just need to pop once
                      Navigator.pop(context);
                    } else {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  }
                },
                icon: const Icon(Icons.edit),
                label: Text(widget.deckIds != null && widget.deckIds!.length > 1
                    ? 'Back to Decks'
                    : 'Back to Flashcard Editor'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

