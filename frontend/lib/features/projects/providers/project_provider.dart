import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/network/api_client.dart';

final projectListProvider = FutureProvider<List<dynamic>>((ref) async {
  final response = await apiClient.dio.get('/projects/');
  return response.data as List<dynamic>;
});

final projectDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, projectId) async {
  final response = await apiClient.dio.get('/projects/$projectId');
  return response.data as Map<String, dynamic>;
});
