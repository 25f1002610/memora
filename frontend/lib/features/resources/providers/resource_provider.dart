import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recall_frontend/core/network/api_client.dart';

final resourceListProvider = FutureProvider<List<dynamic>>((ref) async {
  // We haven't implemented the GET /resources endpoint yet, but this is ready for when we do!
  final response = await apiClient.dio.get('/resources/');
  return response.data as List<dynamic>;
});
