import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:recall_frontend/core/theme/app_theme.dart';
import 'package:recall_frontend/features/resources/providers/resource_provider.dart';
import 'package:recall_frontend/features/resources/screens/chat_bottom_sheet.dart';

class ResourceDetailScreen extends ConsumerWidget {
  final int resourceId;

  const ResourceDetailScreen({Key? key, required this.resourceId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resourceAsync = ref.watch(resourceDetailProvider(resourceId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resource Details'),
      ),
      body: resourceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (resource) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource['title'] ?? 'Untitled Resource',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      resource['type'] == 'url' ? Icons.link : Icons.description,
                      color: AppTheme.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        resource['source_url'] ?? 'No source URL',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Tags Section
                if (resource['tags'] != null && (resource['tags'] as List).isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (resource['tags'] as List).map((tag) => Chip(
                      label: Text(tag['name']),
                      backgroundColor: AppTheme.surfaceColor,
                      side: BorderSide.none,
                    )).toList(),
                  ),
                  const SizedBox(height: 32),
                ],

                // AI Summary Section
                if (resource['summary'] != null) ...[
                  Text(
                    'AI Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                    ),
                    child: MarkdownBody(
                      data: resource['summary'],
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(color: AppTheme.textPrimary, fontSize: 16, height: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // Full Content Section
                Text(
                  'Full Content',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (resource['content'] != null && str(resource['content']).isNotEmpty)
                  MarkdownBody(
                    data: resource['content'],
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(color: AppTheme.textSecondary, fontSize: 15, height: 1.6),
                    ),
                  )
                else
                  Text(
                    'No content available.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
              ],
            ),
          );
        }
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => ChatBottomSheet(resourceId: resourceId),
          );
        },
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text('Chat with AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// helper for content string check
String str(dynamic value) => value?.toString() ?? '';
