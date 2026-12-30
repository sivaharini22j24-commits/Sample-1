import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_form_sheet.dart';

class SkillsScreen extends ConsumerStatefulWidget {
  const SkillsScreen({super.key});

  @override
  ConsumerState<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends ConsumerState<SkillsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  SkillStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skills'),
        actions: [
          IconButton(
            tooltip: 'Add skill',
            onPressed: () => showSkillFormSheet(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showSkillFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add skill'),
      ),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load skills.\n$error'),
          ),
        ),
        data: (value) {
          final skills =
              value.skills.where((skill) {
                final normalizedQuery = _query.trim().toLowerCase();
                final matchesQuery =
                    normalizedQuery.isEmpty ||
                    skill.name.toLowerCase().contains(normalizedQuery) ||
                    (skill.description?.toLowerCase().contains(
                          normalizedQuery,
                        ) ??
                        false) ||
                    (skill.category?.toLowerCase().contains(normalizedQuery) ??
                        false);
                return matchesQuery &&
                    (_statusFilter == null ||
                        value.statusOf(skill.id) == _statusFilter);
              }).toList()..sort(
                (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
              );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (text) => setState(() => _query = text),
                  decoration: InputDecoration(
                    hintText: 'Search skills or topics',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterChip('All', null),
                    for (final status in SkillStatus.values)
                      _filterChip(status.label, status),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: skills.isEmpty
                    ? _EmptySkills(
                        hasSkills: value.skills.isNotEmpty,
                        onAdd: () => showSkillFormSheet(context),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: skills.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final skill = skills[index];
                          final status = value.statusOf(skill.id);
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: status == SkillStatus.ready
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.secondaryContainer
                                    : Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerHigh,
                                child: Icon(status.icon),
                              ),
                              title: Text(skill.name),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  [
                                    status.label,
                                    if (skill.category != null) skill.category!,
                                    skill.difficulty.label,
                                  ].join(' • '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () =>
                                  context.go(AppRoutes.skillDetail(skill.id)),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, SkillStatus? status) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _statusFilter == status,
        onSelected: (_) => setState(() => _statusFilter = status),
      ),
    );
  }
}

class _EmptySkills extends StatelessWidget {
  const _EmptySkills({required this.hasSkills, required this.onAdd});

  final bool hasSkills;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasSkills ? Icons.search_off_rounded : Icons.lightbulb_outline,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              hasSkills ? 'No matching skills' : 'Start your learning map',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              hasSkills
                  ? 'Try a different search or status filter.'
                  : 'Add a skill, then connect the topics you need first.',
              textAlign: TextAlign.center,
            ),
            if (!hasSkills) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add your first skill'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
