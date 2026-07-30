import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/network/api_client.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

final resourceListProvider = FutureProvider<List<dynamic>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  
  if (query.isNotEmpty) {
    final response = await apiClient.dio.get('/resources/search', queryParameters: {'query': query});
    return response.data as List<dynamic>;
  }
  
  final response = await apiClient.dio.get('/resources/');
  return response.data as List<dynamic>;
});

final resourceDetailProvider = FutureProvider.family<dynamic, int>((ref, id) async {
  final response = await apiClient.dio.get('/resources/$id');
  return response.data;
});

class ChatMessage {
  final String role;
  final String content;
  ChatMessage({required this.role, required this.content});
}
