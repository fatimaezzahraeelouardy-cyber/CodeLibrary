import 'package:flutter/foundation.dart';

import '../models/quiz_question.dart';
import '../data/quiz_data.dart';

class QuizProvider extends ChangeNotifier {
  final List<QuizQuestion> _questions = demoQuiz;
  int _current = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _finished = false;

  List<QuizQuestion> get questions => _questions;
  int get current => _current;
  int get score => _score;
  int? get selectedIndex => _selectedIndex;
  bool get finished => _finished;
  QuizQuestion get currentQuestion => _questions[_current];

  void answer(int index) {
    if (_selectedIndex != null ||
        _finished ||
        index < 0 ||
        index >= currentQuestion.options.length) {
      return;
    }
    _selectedIndex = index;
    if (index == currentQuestion.correctIndex) _score++;
    notifyListeners();
  }

  void next() {
    if (_finished || _selectedIndex == null) return;
    if (_current < _questions.length - 1) {
      _current++;
      _selectedIndex = null;
      notifyListeners();
    } else {
      _finished = true;
      notifyListeners();
    }
  }

  void restart() {
    _current = 0;
    _score = 0;
    _selectedIndex = null;
    _finished = false;
    notifyListeners();
  }
}
