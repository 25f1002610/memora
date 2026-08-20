import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recall_frontend/features/projects/providers/project_provider.dart';
import 'package:recall_frontend/core/theme/app_theme.dart';
import 'package:recall_frontend/features/auth/application/auth_provider.dart';
import 'package:recall_frontend/features/projects/screens/create_project_dialog.dart';
import 'package:recall_frontend/features/resources/providers/resource_provider.dart';
import 'package:recall_frontend/features/capture/screens/capture_dialog.dart';
import 'package:recall_frontend/features/collections/providers/collections_provider.dart';
import 'package:recall_frontend/core/network/api_client.dart';
import 'package:recall_frontend/core/network/websocket_client.dart';
import 'package:recall_frontend/features/review/providers/review_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<Map<String, dynamic>>>(webSocketStreamProvider, (previous, next) {
      next.whenData((message) {
        if (message['event'] == 'resource_updated') {
          ref.invalidate(resourceListProvider);
        }
      });
    });

    final projectsAsync = ref.watch(projectListProvider);
    final resourcesAsync = ref.watch(resourceListProvider);
    final collectionsAsync = ref.watch(collectionsProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final reviewQueueAsync = ref.watch(dailyReviewQueueProvider);
    final recommendationsAsync = ref.watch(recommendationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Workspace'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.settings),
            onSelected: (value) async {
              if (value == 'logout') {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Ask your AI or search by keyword...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).update(value);
              },
            ),
          ),
          Expanded(
            child: projectsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 48),
                    const SizedBox(height: 16),
                    Text('Failed to load workspace.', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(err.toString(), style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        GoRouter.of(context).go('/login');
                      },
                      child: const Text('Go to Login'),
                    ),
                  ],
                ),
              ),
              data: (projects) {
                return resourcesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error loading resources: $err')),
                  data: (resources) {
                    if (projects.isEmpty && resources.isEmpty && searchQuery.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.folder_open, size: 64, color: AppTheme.textSecondary),
                            const SizedBox(height: 16),
                            Text('Your Workspace is Empty', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text('Click + to create a project or save a link.', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        const SizedBox(height: 8),
                        reviewQueueAsync.when(
                          data: (queue) {
                            if (queue.isEmpty) return const SizedBox.shrink();
                            return Card(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.2)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.psychology, color: AppTheme.primaryColor, size: 36),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Daily Active Recall',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'You have ${queue.length} items due for review today.',
                                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      onPressed: () {
                                        context.push('/review');
                                      },
                                      child: const Text('Start'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (e, s) => const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 16),
                        if (searchQuery.isEmpty && projects.isNotEmpty) ...[
                          Text('Projects', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          ...projects.map((project) => Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.folder, color: AppTheme.primaryColor),
                              title: Text(project['title'] ?? 'Untitled'),
                              subtitle: Text(project['status'] ?? 'active'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                if (project['id'] != null) {
                                  context.push('/projects/${project['id']}');
                                }
                              },
                            ),
                          )),
                          const Divider(height: 32),
                          // Collections Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Smart Collections', style: Theme.of(context).textTheme.titleLarge),
                              TextButton.icon(
                                icon: const Icon(Icons.auto_awesome),
                                label: const Text('Organize'),
                                onPressed: () async {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('AI is clustering your resources...')),
                                  );
                                  try {
                                    await apiClient.dio.post('/collections/smart');
                                    ref.invalidate(collectionsProvider);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Smart Collections Generated!')),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Failed: $e')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          collectionsAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (err, stack) => Center(child: Text('Error: $err')),
                            data: (collections) {
                              if (collections.isEmpty) {
                                return const Center(child: Text('No collections yet. Tap Organize!'));
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: collections.length,
                                itemBuilder: (context, index) {
                                  final coll = collections[index];
                                  final rCount = (coll['resources'] as List).length;
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(Icons.folder_special, color: Colors.amber),
                                      title: Text(coll['title'] ?? 'Untitled'),
                                      subtitle: Text('$rCount resources'),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          builder: (context) {
                                            final resourcesList = coll['resources'] as List;
                                            return SafeArea(
                                              child: Padding(
                                                padding: const EdgeInsets.all(16.0),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      coll['title'] ?? 'Collection',
                                                      style: Theme.of(context).textTheme.titleLarge,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      coll['description'] ?? 'Auto-generated collection.',
                                                      style: Theme.of(context).textTheme.bodyMedium,
                                                    ),
                                                    const Divider(height: 24),
                                                    if (resourcesList.isEmpty)
                                                      const Padding(
                                                        padding: EdgeInsets.symmetric(vertical: 16.0),
                                                        child: Center(child: Text('No resources in this collection.')),
                                                      )
                                                    else
                                                      Flexible(
                                                        child: ListView.builder(
                                                          shrinkWrap: true,
                                                          itemCount: resourcesList.length,
                                                          itemBuilder: (context, rIndex) {
                                                            final res = resourcesList[rIndex];
                                                            return ListTile(
                                                              leading: Icon(
                                                                res['type'] == 'url' ? Icons.link : Icons.description,
                                                                color: AppTheme.textSecondary,
                                                              ),
                                                              title: Text(res['title'] ?? 'Untitled'),
                                                              trailing: const Icon(Icons.chevron_right),
                                                              onTap: () {
                                                                Navigator.pop(context);
                                                                if (res['id'] != null) {
                                                                  context.push('/resources/${res['id']}');
                                                                }
                                                              },
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const Divider(height: 32),
                          // AI Recommendations Section
                          recommendationsAsync.when(
                            data: (recommendations) {
                              if (recommendations.isEmpty) return const SizedBox.shrink();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Recommended for You', style: Theme.of(context).textTheme.titleLarge),
                                      IconButton(
                                        icon: const Icon(Icons.refresh, size: 20),
                                        onPressed: () => ref.invalidate(recommendationsProvider),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 120,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: recommendations.length,
                                      itemBuilder: (context, recIndex) {
                                        final rec = recommendations[recIndex];
                                        return Container(
                                          width: 220,
                                          margin: const EdgeInsets.only(right: 12),
                                          child: Card(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(12),
                                              onTap: () {
                                                if (rec['id'] != null) {
                                                  context.push('/resources/${rec['id']}');
                                                }
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.all(12.0),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Icon(
                                                      rec['type'] == 'url' ? Icons.link : Icons.description,
                                                      color: AppTheme.primaryColor,
                                                      size: 20,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Expanded(
                                                      child: Text(
                                                        rec['title'] ?? 'Untitled',
                                                        maxLines: 2,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    const Text(
                                                      'Resurfaced',
                                                      style: TextStyle(
                                                        color: Colors.amber,
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const Divider(height: 32),
                                ],
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, s) => const SizedBox.shrink(),
                          ),
                        ],
                        if (resources.isNotEmpty) ...[
                          Text(searchQuery.isNotEmpty ? 'Search Results' : 'Saved Resources', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          ...resources.map((resource) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(
                                resource['type'] == 'url' ? Icons.link : Icons.description,
                                color: AppTheme.textSecondary
                              ),
                              title: Text(resource['title'] ?? 'Untitled'),
                              subtitle: Text(resource['status'] == 'processing' ? 'Processing with AI...' : (resource['summary'] ?? 'Ready')),
                              trailing: resource['status'] == 'processing' 
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.chevron_right),
                              onTap: () {
                                if (resource['id'] != null) {
                                  context.push('/resources/${resource['id']}');
                                }
                              },
                            ),
                          )),
                        ],
                      ],
                    );
                  }
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.folder),
                    title: const Text('New Project'),
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => const CreateProjectDialog(),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.bookmark_add),
                    title: const Text('Save Resource / Link'),
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => const CaptureDialog(),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
