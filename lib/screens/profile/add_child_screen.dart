import 'package:flutter/material.dart';

import '../../data/repositories/child_repository.dart';
import '../../models/category.dart';
import '../../models/child.dart';
import '../../theme/app_colors.dart';
import '../../widgets/choice_pill.dart';

const _traitOptions = [
  'Curious',
  'Energetic',
  'Shy',
  'Creative',
  'Social',
  'Calm',
  'Independent',
  'Adventurous',
];

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key, this.child});

  final Child? child;

  /// Returns 'added', 'updated', or 'removed' if a change was saved, else null.
  static Future<String?> push(BuildContext context, {Child? child}) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => AddChildScreen(child: child)),
    );
  }

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.child?.name);
  late int _birthYear =
      widget.child?.birthYear ?? (DateTime.now().year - 4);
  late final Set<String> _selectedTraits = {...?widget.child?.traits};
  late final Set<String> _selectedInterests = {...?widget.child?.interests};
  bool _isSubmitting = false;

  bool get _isEditing => widget.child != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      if (_isEditing) {
        await ChildRepository.update(
          id: widget.child!.id,
          name: _nameController.text.trim(),
          birthYear: _birthYear,
          traits: _selectedTraits.toList(),
          interests: _selectedInterests.toList(),
        );
      } else {
        await ChildRepository.create(
          name: _nameController.text.trim(),
          birthYear: _birthYear,
          traits: _selectedTraits.toList(),
          interests: _selectedInterests.toList(),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save. $e')),
        );
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(_isEditing ? 'updated' : 'added');
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Child'),
        content: Text(
          'Remove ${widget.child!.name} from your profile? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isSubmitting = true);
    try {
      await ChildRepository.delete(widget.child!.id);
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not remove. $e')),
        );
      }
      return;
    }
    if (mounted) Navigator.of(context).pop('removed');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentYear = DateTime.now().year;
    final birthYearOptions = [
      for (var age = 3; age <= 6; age++) currentYear - age,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Child' : 'Add Child'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _isSubmitting ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                "Child's name",
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: "Child's name"),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a name'
                    : null,
              ),
              const SizedBox(height: 20),
              Text(
                'Age',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final year in birthYearOptions)
                    ChoicePill(
                      label: '${currentYear - year} yrs',
                      selected: year == _birthYear,
                      onTap: () => setState(() => _birthYear = year),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Personality traits',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final trait in _traitOptions)
                    ChoicePill(
                      label: trait,
                      selected: _selectedTraits.contains(trait),
                      onTap: () => setState(() {
                        if (!_selectedTraits.remove(trait)) {
                          _selectedTraits.add(trait);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Interests',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (label, iconName) in interestOptions)
                    ChoicePill(
                      label: label,
                      selected: _selectedInterests.contains(iconName),
                      onTap: () => setState(() {
                        if (!_selectedInterests.remove(iconName)) {
                          _selectedInterests.add(iconName);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _save,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Add Child'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
