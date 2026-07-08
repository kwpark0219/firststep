import 'package:flutter/material.dart';

import '../../data/repositories/category_repository.dart';
import '../../data/repositories/teacher_repository.dart';
import '../../models/category.dart';
import '../../models/teacher.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/choice_pill.dart';
import '../../widgets/section_header.dart';
import '../../widgets/teacher_card.dart';
import '../teacher_profile/teacher_profile_screen.dart';

const _ages = ['3 years', '4 years', '5 years', '6 years'];
const _whens = ['Today', 'Tomorrow', 'Weekend'];
const _locationFilters = [
  (label: 'At Home', type: LocationType.homeVisit),
  (label: 'Studio', type: LocationType.studio),
  (label: 'Online', type: LocationType.online),
];
const _moreCategory = Category(
  id: 'more',
  name: 'More',
  icon: Icons.more_horiz_rounded,
);

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  String _selectedAge = _ages.first;
  LocationType _selectedLocation = LocationType.homeVisit;
  String? _selectedWhen;
  String _query = '';

  List<Category> _categories = [];
  List<Teacher> _allTeachers = [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        CategoryRepository.fetchAll(),
        TeacherRepository.fetchAll(),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<Category>;
        _allTeachers = results[1] as List<Teacher>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Teacher> get _filteredTeachers {
    final query = _query.trim().toLowerCase();
    return _allTeachers.where((teacher) {
      final matchesLocation = teacher.locationType == _selectedLocation;
      final matchesQuery =
          query.isEmpty ||
          teacher.name.toLowerCase().contains(query) ||
          teacher.subject.toLowerCase().contains(query);
      return matchesLocation && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Text(
          'Could not load classes.\n$_error',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    final results = _filteredTeachers;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _SearchBar(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _query = value);
            },
          ),
          const SizedBox(height: 20),
          _FilterSection(
            title: 'Age',
            children: [
              for (final age in _ages)
                ChoicePill(
                  label: age,
                  selected: age == _selectedAge,
                  onTap: () => setState(() => _selectedAge = age),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _FilterSection(
            title: 'Location',
            children: [
              for (final location in _locationFilters)
                ChoicePill(
                  label: location.label,
                  selected: location.type == _selectedLocation,
                  onTap: () =>
                      setState(() => _selectedLocation = location.type),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _FilterSection(
            title: 'When',
            children: [
              for (final when in _whens)
                ChoicePill(
                  label: when,
                  selected: when == _selectedWhen,
                  onTap: () => setState(
                    () => _selectedWhen = when == _selectedWhen ? null : when,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'All Categories'),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == _categories.length) {
                  return const CategoryTile(category: _moreCategory, index: 0);
                }
                return CategoryTile(
                  category: _categories[index],
                  index: index,
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${results.length} ${results.length == 1 ? 'class' : 'classes'} found',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const _EmptyResults()
          else
            for (final teacher in results) ...[
              TeacherCard(
                teacher: teacher,
                onTap: () => TeacherProfileScreen.open(context, teacher),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.search_rounded, color: AppColors.textSecondary),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                hintText: 'Search classes or teachers',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.tune_rounded,
              size: 20,
              color: AppColors.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: children),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            'No classes match your filters yet.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
