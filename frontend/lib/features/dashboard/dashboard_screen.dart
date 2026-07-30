import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recall_frontend/features/projects/providers/project_provider.dart';
import 'package:recall_frontend/core/theme/app_theme.dart';
import 'package:recall_frontend/features/auth/application/auth_provider.dart';
import 'package:recall_frontend/features/projects/screens/create_project_dialog.dart';
import 'package:recall_frontend/features/resources/providers/resource_provider.dart';
import 'package:recall_frontend/features/capture/screens/capture_dialog.dart';
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectListProvider);
    final resourcesAsync = ref.watch(resourceListProvider);
    final searchQuery = ref.watch(searchQueryProvider);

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
