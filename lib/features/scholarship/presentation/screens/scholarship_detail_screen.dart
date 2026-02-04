import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/scholarship_provider.dart';

class ScholarshipDetailScreen extends ConsumerWidget {
  final String scholarshipId;
  const ScholarshipDetailScreen({super.key, required this.scholarshipId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scholarshipAsync = ref.watch(
      scholarshipDetailProvider(scholarshipId),
    );
    final theme = Theme.of(context);

    return Scaffold(
      body: scholarshipAsync.when(
        data: (scholarship) {
          return CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    scholarship.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black45,
                        ),
                      ],
                    ),
                  ),
                  background: scholarship.imageUrl != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              scholarship.imageUrl!,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.7),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          color: theme.colorScheme.primary,
                          child: const Icon(
                            Icons.school,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Deadline Card
                      Card(
                        color: scholarship.isExpired
                            ? Colors.grey.shade300
                            : scholarship.daysUntilDeadline <= 7
                            ? Colors.red.shade50
                            : theme.colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: scholarship.isExpired
                                    ? Colors.grey
                                    : scholarship.daysUntilDeadline <= 7
                                    ? Colors.red
                                    : theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Application Deadline',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    Text(
                                      DateFormat(
                                        'MMMM dd, yyyy',
                                      ).format(scholarship.deadline),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (!scholarship.isExpired)
                                      Text(
                                        '${scholarship.daysUntilDeadline} days remaining',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  scholarship
                                                          .daysUntilDeadline <=
                                                      7
                                                  ? Colors.red
                                                  : theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn().slideX(begin: -0.2, end: 0),

                      const SizedBox(height: 24),

                      // Description Section
                      _SectionCard(
                        title: 'Description',
                        icon: Icons.description,
                        content: scholarship.description,
                      ),

                      const SizedBox(height: 16),

                      // Eligibility Section
                      _SectionCard(
                        title: 'Eligibility Criteria',
                        icon: Icons.check_circle_outline,
                        content: scholarship.eligibility,
                      ),

                      const SizedBox(height: 16),

                      // Benefits Section
                      _SectionCard(
                        title: 'Benefits',
                        icon: Icons.card_giftcard,
                        content: scholarship.benefits,
                      ),

                      const SizedBox(height: 100), // Space for FAB
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text('Failed to load scholarship details'),
              TextButton(
                onPressed: () =>
                    ref.invalidate(scholarshipDetailProvider(scholarshipId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: scholarshipAsync.maybeWhen(
        data: (scholarship) => !scholarship.isExpired
            ? FloatingActionButton.extended(
                onPressed: () => context.push('/apply/${scholarship.id}'),
                icon: const Icon(Icons.send),
                label: const Text('Apply Now'),
              ).animate().scale(delay: 300.ms)
            : null,
        orElse: () => null,
      ),
    );
  }
}

class _SectionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final String content;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.content,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(widget.icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(widget.content, style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }
}
