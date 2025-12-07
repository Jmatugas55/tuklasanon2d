import 'package:flutter/material.dart';
import '../models/game_models.dart';

/// Quiz System - Manages quiz popups, lessons, and answer validation
class QuizSystem {
  // Quiz state
  late Quiz currentQuiz;
  int selectedAnswerIndex = -1;
  bool quizAnswered = false;
  bool showFeedback = false;
  String feedbackMessage = '';
  Color feedbackColor = Colors.transparent;

  // Lesson state
  String? currentLessonContent;
  bool showingLesson = false;
  int lessonScrollPosition = 0;

  // Quiz tracking
  int correctAnswers = 0;
  int totalQuestionsAsked = 0;
  double quizScore = 0;
  List<QuizAnswer> answersHistory = [];

  // UI State
  bool quizVisible = false;
  bool popupAnimating = false;
  double popupAnimationProgress = 0;

  // Timing
  double questionStartTime = 0;
  double answerTimeLimit = 30; // seconds per question

  QuizSystem();

  /// Display a quiz to the player
  void displayQuiz(Quiz quiz) {
    currentQuiz = quiz;
    selectedAnswerIndex = -1;
    quizAnswered = false;
    showFeedback = false;
    quizVisible = true;
    popupAnimating = true;
    popupAnimationProgress = 0;
    questionStartTime = DateTime.now().millisecondsSinceEpoch / 1000;

    totalQuestionsAsked++;
  }

  /// Submit player's answer to current quiz
  void submitAnswer(int answerIndex) {
    if (quizAnswered || selectedAnswerIndex != -1) return;

    selectedAnswerIndex = answerIndex;
    quizAnswered = true;

    // Calculate time spent
    double currentTime = DateTime.now().millisecondsSinceEpoch / 1000;
    int timeSpent = (currentTime - questionStartTime).toInt();

    // Check if answer is correct
    bool isCorrect = currentQuiz.isAnswerCorrect(answerIndex);

    // Record answer
    var quizAnswer = QuizAnswer(
      quizId: currentQuiz.id,
      selectedAnswerIndex: answerIndex,
      isCorrect: isCorrect,
      timeSpentSeconds: timeSpent,
    );
    answersHistory.add(quizAnswer);

    // Show feedback
    showFeedback = true;
    if (isCorrect) {
      correctAnswers++;
      feedbackMessage = '✓ Correct! ${currentQuiz.explanation}';
      feedbackColor = Colors.green;
    } else {
      feedbackMessage = '✗ Wrong. ${currentQuiz.explanation}';
      feedbackColor = Colors.red;
    }

    // Calculate running score
    quizScore = (correctAnswers / totalQuestionsAsked) * 100;
  }

  /// Close current quiz
  void closeQuiz() {
    quizVisible = false;
    popupAnimating = true;
    popupAnimationProgress = 1;
  }

  /// Reset quiz system for new session
  void resetQuizSession() {
    selectedAnswerIndex = -1;
    quizAnswered = false;
    showFeedback = false;
    feedbackMessage = '';
    correctAnswers = 0;
    totalQuestionsAsked = 0;
    quizScore = 0;
    answersHistory.clear();
    quizVisible = false;
  }

  /// Display lesson content
  void displayLesson(String lessonContent) {
    currentLessonContent = lessonContent;
    showingLesson = true;
    lessonScrollPosition = 0;
    popupAnimating = true;
    popupAnimationProgress = 0;
  }

  /// Close lesson
  void closeLesson() {
    showingLesson = false;
    popupAnimating = true;
    popupAnimationProgress = 1;
  }

  /// Scroll lesson content
  void scrollLesson(double deltaScroll) {
    lessonScrollPosition += deltaScroll.toInt();
    if (lessonScrollPosition < 0) lessonScrollPosition = 0;
  }

  /// Update animation progress
  void updateAnimationProgress(double progress) {
    popupAnimationProgress = progress.clamp(0, 1);
  }

  /// Get current quiz data for UI rendering
  Map<String, dynamic> getQuizUIData() {
    return {
      'visible': quizVisible,
      'question': currentQuiz.question,
      'options': currentQuiz.options,
      'selectedIndex': selectedAnswerIndex,
      'answered': quizAnswered,
      'showFeedback': showFeedback,
      'feedback': feedbackMessage,
      'feedbackColor': feedbackColor,
      'difficulty': currentQuiz.difficulty,
      'topic': currentQuiz.topic,
      'animationProgress': popupAnimationProgress,
    };
  }

  /// Get current lesson data for UI rendering
  Map<String, dynamic> getLessonUIData() {
    return {
      'visible': showingLesson,
      'content': currentLessonContent ?? '',
      'scrollPosition': lessonScrollPosition,
      'animationProgress': popupAnimationProgress,
    };
  }

  /// Get quiz statistics
  Map<String, dynamic> getStatistics() {
    return {
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestionsAsked,
      'score': quizScore.toStringAsFixed(1),
      'scorePercentage': '${(quizScore).toStringAsFixed(0)}%',
      'answersHistory': answersHistory
          .map((answer) => answer.toJson())
          .toList(),
    };
  }

  /// Check if player passed quiz session (70% threshold)
  bool hasPassedQuizSession() {
    return quizScore >= 70;
  }

  /// Get feedback on quiz performance
  String getPerformanceFeedback() {
    if (totalQuestionsAsked == 0) return 'No quizzes completed yet.';

    if (quizScore >= 90) {
      return '🌟 Excellent! You mastered this topic!';
    } else if (quizScore >= 80) {
      return '✓ Great job! You understand the concepts well.';
    } else if (quizScore >= 70) {
      return '✓ Good! You passed. Practice more to improve.';
    } else if (quizScore >= 50) {
      return '⚠ You need more practice on this topic.';
    } else {
      return '✗ Review the lesson and try again.';
    }
  }

  /// Get recommended next step
  String getRecommendedNextStep() {
    if (quizScore >= 80) {
      return 'Ready for the next level!';
    } else if (quizScore >= 70) {
      return 'Consider reviewing the lesson before moving on.';
    } else {
      return 'Please review the lesson and practice more quizzes.';
    }
  }

  /// Create summary report for session
  Map<String, dynamic> generateSessionReport() {
    return {
      'totalQuestionsAnswered': totalQuestionsAsked,
      'correctAnswers': correctAnswers,
      'incorrectAnswers': totalQuestionsAsked - correctAnswers,
      'scorePercentage': quizScore.toStringAsFixed(1),
      'passed': hasPassedQuizSession(),
      'feedback': getPerformanceFeedback(),
      'nextStep': getRecommendedNextStep(),
      'answersDetail': answersHistory
          .map((a) => {
                'quizId': a.quizId,
                'correct': a.isCorrect,
                'timeSpent': a.timeSpentSeconds,
              })
          .toList(),
      'averageTimePerQuestion': _calculateAverageTime(),
      'completionTime': _getTotalTime(),
    };
  }

  /// Calculate average time spent per question
  double _calculateAverageTime() {
    if (answersHistory.isEmpty) return 0;
    int totalTime =
        answersHistory.fold(0, (sum, answer) => sum + answer.timeSpentSeconds);
    return totalTime / answersHistory.length;
  }

  /// Get total completion time
  int _getTotalTime() {
    if (answersHistory.isEmpty) return 0;
    return answersHistory.fold(0, (sum, answer) => sum + answer.timeSpentSeconds);
  }

  /// Export statistics for analytics
  Map<String, dynamic> exportStatistics() {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'sessionStats': getStatistics(),
      'report': generateSessionReport(),
      'performanceMetrics': {
        'accuracy': quizScore,
        'speed': _calculateAverageTime(),
        'consistency': _calculateConsistency(),
      },
    };
  }

  /// Calculate consistency of answers (how steady performance is)
  double _calculateConsistency() {
    if (answersHistory.length < 2) return 100.0;

    // Simple metric: calculate standard deviation of correct answers
    List<double> correctnessValues = answersHistory
        .map((a) => a.isCorrect ? 1.0 : 0.0)
        .toList();

    double mean = correctnessValues.fold(0.0, (double a, b) => a + b) / correctnessValues.length;
    double variance = correctnessValues
        .fold(0.0, (double sum, value) => sum + ((value - mean) * (value - mean))) /
        correctnessValues.length;
    
    return 100.0 - (variance * 100); // Convert to percentage (inverted)
  }
}

/// Quiz Display Widget - Flutter UI component for showing quizzes
class QuizPopup extends StatefulWidget {
  final Quiz quiz;
  final Function(int)? onAnswerSelected;
  final VoidCallback? onClose;
  final double animationProgress;

  const QuizPopup({
    super.key,
    required this.quiz,
    this.onAnswerSelected,
    this.onClose,
    this.animationProgress = 0,
  });

  @override
  State<QuizPopup> createState() => _QuizPopupState();
}

class _QuizPopupState extends State<QuizPopup>
    with SingleTickerProviderStateMixin {
  int? selectedAnswerIndex;
  bool isAnswered = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.0)
          .animate(_animationController),
      child: AlertDialog(
        title: Text(
          'Question',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question text
            Text(
              widget.quiz.question,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // Difficulty badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getDifficultyColor(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Difficulty: ${widget.quiz.difficulty}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Answer options
            ListView.builder(
              shrinkWrap: true,
              itemCount: widget.quiz.options.length,
              itemBuilder: (context, index) {
                bool isSelected = selectedAnswerIndex == index;
                bool isCorrect =
                    index == widget.quiz.correctAnswerIndex && isAnswered;
                bool isWrong = selectedAnswerIndex == index &&
                    index != widget.quiz.correctAnswerIndex &&
                    isAnswered;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GestureDetector(
                    onTap: isAnswered
                        ? null
                        : () {
                            setState(() {
                              selectedAnswerIndex = index;
                              isAnswered = true;
                              widget.onAnswerSelected?.call(index);
                            });
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? Colors.green.shade100
                            : isWrong
                                ? Colors.red.shade100
                                : isSelected
                                    ? Colors.blue.shade100
                                    : Colors.grey.shade100,
                        border: Border.all(
                          color: isCorrect
                              ? Colors.green
                              : isWrong
                                  ? Colors.red
                                  : isSelected
                                      ? Colors.blue
                                      : Colors.grey,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Text(
                            String.fromCharCode(65 + index), // A, B, C, D
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(widget.quiz.options[index]),
                          ),
                          if (isCorrect)
                            const Icon(Icons.check_circle,
                                color: Colors.green),
                          if (isWrong)
                            const Icon(Icons.cancel, color: Colors.red),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed:
                isAnswered ? widget.onClose : null,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor() {
    switch (widget.quiz.difficulty) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}

/// Lesson Display Widget - Flutter UI component for showing lesson content
class LessonOverlay extends StatefulWidget {
  final String lessonContent;
  final VoidCallback? onClose;

  const LessonOverlay({
    super.key,
    required this.lessonContent,
    this.onClose,
  });

  @override
  State<LessonOverlay> createState() => _LessonOverlayState();
}

class _LessonOverlayState extends State<LessonOverlay>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
          .animate(_animationController),
      child: Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Container(
              color: Colors.blue,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '📚 Lesson',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                child: MarkdownViewer(content: widget.lessonContent),
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: widget.onClose,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple Markdown Viewer for displaying lesson content
class MarkdownViewer extends StatelessWidget {
  final String content;

  const MarkdownViewer({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _parseMarkdown(content),
    );
  }

  List<Widget> _parseMarkdown(String text) {
    List<Widget> widgets = [];
    List<String> lines = text.split('\n');

    for (var line in lines) {
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 8));
      } else if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              line.substring(2),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      } else if (line.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              line.substring(3),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        );
      } else if (line.startsWith('- ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: Text('• ${line.substring(2)}'),
          ),
        );
      } else if (line.startsWith('```')) {
        widgets.add(const SizedBox(height: 8));
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(line),
          ),
        );
      }
    }

    return widgets;
  }
}
