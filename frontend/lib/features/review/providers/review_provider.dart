import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/network/api_client.dart';

final dailyReviewQueueProvider = FutureProvider<List<dynamic>>((ref) async {
  final response = await apiClient.dio.get('/reviews/daily');
  return response.data as List<dynamic>;
});

final recommendationsProvider = FutureProvider<List<dynamic>>((ref) async {
  final response = await apiClient.dio.get('/recommendations');
  return response.data as List<dynamic>;
});

final flashcardsProvider = FutureProvider.family<List<dynamic>, int>((ref, resourceId) async {
  final response = await apiClient.dio.get('/reviews/generate-questions/$resourceId');
  return response.data['questions'] as List<dynamic>;
});

Future<void> submitReviewScore(WidgetRef ref, int resourceId, int score) async {
  await apiClient.dio.post('/reviews/submit', data: {
    'resource_id': resourceId,
    'score': score,
  });
  ref.invalidate(dailyReviewQueueProvider);
}
