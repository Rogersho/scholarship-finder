import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../application/providers/application_provider.dart';
import '../../../application/data/models/application_model.dart';
import '../../../scholarship/providers/scholarship_provider.dart';
import '../../../../core/services/storage_service.dart';

class ManageApplicationsScreen extends ConsumerStatefulWidget {
  const ManageApplicationsScreen({super.key});

  @override
  ConsumerState<ManageApplicationsScreen> createState() =>
      _ManageApplicationsScreenState();
}

class _ManageApplicationsScreenState
    extends ConsumerState<ManageApplicationsScreen> {
  @override
  Widget build(BuildContext context) {
    final applicationsAsync = ref.watch(allApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Applications')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allApplicationsProvider);
        },
        child: applicationsAsync.when(
          data: (applications) {
            if (applications.isEmpty) {
              return const Center(child: Text('No applications found'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: applications.length,
              itemBuilder: (context, index) {
                final application = applications[index];
                return _ApplicationCard(application: application);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  final ApplicationModel application;

  const _ApplicationCard({required this.application});

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    ApplicationStatus status,
  ) async {
    try {
      final repository = ref.read(applicationRepositoryProvider);
      await repository.updateApplicationStatus(
        applicationId: application.id,
        status: status,
      );
      if (context.mounted) {
        ref.invalidate(allApplicationsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status updated to ${status.name}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
      }
    }
  }

  Color _getStatusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.accepted:
        return Colors.green;
      case ApplicationStatus.rejected:
        return Colors.red;
      case ApplicationStatus.underReview:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scholarshipAsync = ref.watch(
      scholarshipDetailProvider(application.scholarshipId),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(16),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  application.applicantName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(application.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor(application.status),
                    ),
                  ),
                  child: Text(
                    application.status.name.toUpperCase().replaceAll('_', ' '),
                    style: TextStyle(
                      color: _getStatusColor(application.status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            scholarshipAsync.maybeWhen(
              data: (scholarship) => Text(
                'Applying for: ${scholarship.title}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              orElse: () => const Text('Loading scholarship details...'),
            ),
            const SizedBox(height: 4),
            Text(
              application.email,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(label: 'Phone', value: application.phone),
                _DetailRow(label: 'Address', value: application.address),
                const SizedBox(height: 16),
                const Text(
                  'Additional Information:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(application.motivation),

                const SizedBox(height: 16),
                if (application.fileUrls.isNotEmpty) ...[
                  const Text(
                    'Attachments:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: application.fileUrls
                        .map(
                          (url) => ActionChip(
                            avatar: const Icon(Icons.download, size: 16),
                            label: Text(
                              'View File ${application.fileUrls.indexOf(url) + 1}',
                            ),
                            onPressed: () async {
                              try {
                                String path = url;
                                // Basic extraction logic assuming standard Supabase URL structure
                                if (url.contains('/application-files/')) {
                                  // Url: .../application-files/some/path/to/file
                                  // We split and get everything after the bucket name
                                  final parts = url.split(
                                    '/application-files/',
                                  );
                                  if (parts.length > 1) {
                                    path = parts[1];
                                    // Decode URI component in case filename has spaces/symbols
                                    path = Uri.decodeComponent(path);
                                  }
                                }

                                final storageService = ref.read(
                                  storageServiceProvider,
                                );
                                final signedUrl = await storageService
                                    .getSignedUrl('application-files', path);
                                launchUrl(Uri.parse(signedUrl));
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Could not open file: $e'),
                                  ),
                                );
                              }
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (application.status != ApplicationStatus.rejected)
                      TextButton(
                        onPressed: () => _updateStatus(
                          context,
                          ref,
                          ApplicationStatus.rejected,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Reject'),
                      ),
                    if (application.status != ApplicationStatus.underReview)
                      TextButton(
                        onPressed: () => _updateStatus(
                          context,
                          ref,
                          ApplicationStatus.underReview,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.orange,
                        ),
                        child: const Text('Mark Under Review'),
                      ),
                    if (application.status != ApplicationStatus.accepted)
                      ElevatedButton(
                        onPressed: () => _updateStatus(
                          context,
                          ref,
                          ApplicationStatus.accepted,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Accept'),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Application'),
                          content: const Text(
                            'Are you sure you want to delete this application? This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true && context.mounted) {
                        try {
                          final repository = ref.read(
                            applicationRepositoryProvider,
                          );
                          await repository.deleteApplication(application.id);
                          if (context.mounted) {
                            ref.invalidate(allApplicationsProvider);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Application deleted'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to delete: $e')),
                            );
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                    label: Text(
                      'Delete Application',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
