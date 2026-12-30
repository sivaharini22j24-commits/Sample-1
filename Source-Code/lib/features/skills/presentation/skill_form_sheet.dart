import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:uuid/uuid.dart';

Future<void> showSkillFormSheet(BuildContext context, {Skill? skill}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => SkillFormSheet(skill: skill),
  );
}

class SkillFormSheet extends ConsumerStatefulWidget {
  const SkillFormSheet({this.skill, super.key});

  final Skill? skill;

  @override
  ConsumerState<SkillFormSheet> createState() => _SkillFormSheetState();
}

class _SkillFormSheetState extends ConsumerState<SkillFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late SkillDifficulty _difficulty;
  String? _nameError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.skill?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.skill?.description ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.skill?.category ?? '',
    );
    _difficulty = widget.skill?.difficulty ?? SkillDifficulty.beginner;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.skill;
    final skill = Skill(
      id: existing?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      description: _emptyAsNull(_descriptionController.text),
      category: _emptyAsNull(_categoryController.text),
      difficulty: _difficulty,
      isUnderstood: existing?.isUnderstood ?? false,
      createdAt: existing?.createdAt ?? DateTime.now().toUtc(),
    );

    setState(() {
      _saving = true;
      _nameError = null;
    });

    try {
      final controller = ref.read(skillGraphProvider.notifier);
      if (existing == null) {
        await controller.createSkill(skill);
      } else {
        await controller.updateSkill(skill);
      }
      if (mounted) Navigator.of(context).pop();
    } on DuplicateSkillNameException catch (error) {
      if (mounted) setState(() => _nameError = error.message);
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save this skill: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _emptyAsNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.skill != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        top: 12,
        right: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEditing ? 'Edit skill' : 'Add a skill',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Give this topic a name and place it in your learning map.',
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Skill name',
                  hintText: 'e.g. Dart fundamentals',
                  errorText: _nameError,
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a skill name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'What will you learn?',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Category (optional)',
                  hintText: 'e.g. Programming',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SkillDifficulty>(
                initialValue: _difficulty,
                decoration: const InputDecoration(labelText: 'Difficulty'),
                items: [
                  for (final difficulty in SkillDifficulty.values)
                    DropdownMenuItem(
                      value: difficulty,
                      child: Text(difficulty.label),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value != null) setState(() => _difficulty = value);
                      },
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(isEditing ? Icons.save_outlined : Icons.add),
                label: Text(isEditing ? 'Save changes' : 'Add skill'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
