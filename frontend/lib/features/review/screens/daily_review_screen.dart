import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recall_frontend/core/theme/app_theme.dart';
import 'package:recall_frontend/features/review/providers/review_provider.dart';

class DailyReviewScreen extends ConsumerStatefulWidget {
  const DailyReviewScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DailyReviewScreen> createState() => _DailyReviewScreenState();
}

class _DailyReviewScreenState extends ConsumerState<DailyReviewScreen> {
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final queueAsync = ref.watch(dailyReviewQueueProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Daily Active Recall'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: queueAsync.when(
        data: (queue) {
          if (queue.isEmpty) {
            return _buildCelebrationScreen();
          }

          if (_currentIndex >= queue.length) {
            return _buildCelebrationScreen();
          }

          final currentItem = queue[_currentIndex];
          final resource = currentItem['resource'];
          final resourceId = resource['id'] as int;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Progress indicator
                  LinearProgressIndicator(
                    value: (_currentIndex) / queue.length,
                    backgroundColor: Theme.of(context).cardColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Card ${_currentIndex + 1} of ${queue.length}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 32),
                  
                  // Flashcard content
                  Expanded(
                    child: Card(
                      color: Theme.of(context).cardColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  resource['type'] == 'url' ? Icons.link : Icons.description,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    resource['title'] ?? 'Untitled',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            
                            const Text(
                              'Active Recall Questions:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // Load flashcard questions using Groq generator provider
                            Expanded(
                              child: ref.watch(flashcardsProvider(resourceId)).when(
                                data: (questions) {
                                  return ListView.builder(
                                    itemCount: questions.length,
                                    itemBuilder: (context, qIndex) {
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 12.0),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${qIndex + 1}. ',
                                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                            ),
                                            Expanded(
                                              child: Text(
                                                questions[qIndex] ?? '',
                                                style: const TextStyle(fontSize: 15, height: 1.4),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                loading: () => const Center(child: CircularProgressIndicator()),
                                error: (err, stack) => Center(child: Text('Error generating questions: $err')),
                              ),
                            ),
                            
                            if (_showAnswer) ...[
                              const Divider(height: 24),
                              const Text(
                                'AI Summary & Key Points:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Text(
                                    resource['summary'] ?? 'No summary available.',
                                    style: const TextStyle(fontSize: 14, height: 1.4),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Interactive controls
                  if (!_showAnswer)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.visibility),
                        label: const Text('Reveal Summary / Answers'),
                        onPressed: () {
                          setState(() {
                            _showAnswer = true;
                          });
                        },
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: _buildRecallButton(
                            label: 'Forgot',
                            score: 1,
                            color: AppTheme.errorColor,
                            resourceId: resourceId,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRecallButton(
                            label: 'Hard',
                            score: 3,
                            color: Colors.amber,
                            resourceId: resourceId,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRecallButton(
                            label: 'Easy',
                            score: 5,
                            color: Colors.green,
                            resourceId: resourceId,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text('Failed to load review queue: $err'),
        ),
      ),
    );
  }

  Widget _buildRecallButton({
    required String label,
    required int score,
    required Color color,
    required int resourceId,
  }) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          side: BorderSide(color: color.withOpacity(0.3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isSubmitting
            ? null
            : () async {
                setState(() {
                  _isSubmitting = true;
                });
                try {
                  await submitReviewScore(ref, resourceId, score);
                  setState(() {
                    _currentIndex++;
                    _showAnswer = false;
                  });
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to submit review: $e')),
                  );
                } finally {
                  setState(() {
                    _isSubmitting = false;
                  });
                }
              },
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildCelebrationScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.stars,
              color: Colors.amber,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Daily Review Complete!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Great job! You\'ve completed today\'s spaced repetition questions to solidify your memory.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                context.go('/');
              },
              child: const Text('Back to Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
