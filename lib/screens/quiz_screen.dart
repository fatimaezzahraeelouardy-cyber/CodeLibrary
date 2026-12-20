import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/quiz_provider.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz de programmation')),
      body: SafeArea(
        child: SingleChildScrollView(
          key: ValueKey((quiz.current, quiz.finished)),
          child: quiz.finished
              ? _resultView(context, quiz)
              : _questionView(context, quiz),
        ),
      ),
    );
  }

  Widget _questionView(BuildContext context, QuizProvider quiz) {
    final q = quiz.currentQuestion;
    final progress = (quiz.current + 1) / quiz.questions.length;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: Colors.grey.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 12),
          Text(
            'Question ${quiz.current + 1} / ${quiz.questions.length}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text(
            q.question,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          ...List.generate(q.options.length, (i) {
            final selected = quiz.selectedIndex == i;
            final correct = i == q.correctIndex;
            Color? bg;
            if (quiz.selectedIndex != null) {
              if (correct) {
                bg = Colors.green.withValues(alpha: 0.2);
              } else if (selected) {
                bg = Colors.red.withValues(alpha: 0.2);
              }
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => quiz.answer(i),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: quiz.selectedIndex == null
                          ? Colors.grey.withValues(alpha: 0.3)
                          : correct
                          ? Colors.green
                          : selected
                          ? Colors.red
                          : Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(q.options[i])),
                      if (quiz.selectedIndex != null && correct)
                        const Icon(Icons.check_circle, color: Colors.green),
                      if (quiz.selectedIndex != null && selected && !correct)
                        const Icon(Icons.cancel, color: Colors.red),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (quiz.selectedIndex != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: Colors.amber),
                  const SizedBox(width: 10),
                  Expanded(child: Text(q.explanation)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: quiz.next,
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  quiz.current < quiz.questions.length - 1
                      ? 'Question suivante'
                      : 'Voir le résultat',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultView(BuildContext context, QuizProvider quiz) {
    final score = quiz.score;
    final total = quiz.questions.length;
    final percent = (score / total * 100).round();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              'Score : $score / $total',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('$percent%', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: quiz.restart,
              icon: const Icon(Icons.refresh),
              label: const Text('Recommencer'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }
}
