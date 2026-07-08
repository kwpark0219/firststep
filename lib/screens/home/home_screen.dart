import 'package:flutter/material.dart';

import '../../data/repositories/category_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/teacher_repository.dart';
import '../../models/category.dart';
import '../../models/teacher.dart';
import '../../navigation/main_tab_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/teacher_card.dart';
import '../teacher_profile/teacher_profile_screen.dart';

const _exploreTabIndex = 1;

class _HomeData {
  const _HomeData({
    required this.parentName,
    required this.categories,
    required this.teachers,
  });

  final String parentName;
  final List<Category> categories;
  final List<Teacher> teachers;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final results = await Future.wait([
      ProfileRepository.fetchFullName(),
      CategoryRepository.fetchAll(),
      TeacherRepository.fetchAll(),
    ]);
    return _HomeData(
      parentName: results[0] as String,
      categories: results[1] as List<Category>,
      teachers: (results[2] as List<Teacher>).take(3).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<_HomeData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load your home screen.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              _HomeHeader(parentName: data.parentName),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Main Categories'),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 0,
                childAspectRatio: 0.72,
                children: [
                  for (var i = 0; i < data.categories.length; i++)
                    CategoryTile(category: data.categories[i], index: i),
                ],
              ),
              const SizedBox(height: 12),
              SectionHeader(
                title: 'Recommended for ${data.parentName}',
                actionLabel: 'View all',
                onAction: () =>
                    MainTabController.of(context).goToTab(_exploreTabIndex),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: data.teachers.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final teacher = data.teachers[index];
                    return SizedBox(
                      width: 320,
                      child: TeacherCard(
                        teacher: teacher,
                        onTap: () =>
                            TeacherProfileScreen.open(context, teacher),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SectionHeader(
                title: 'Nearby Classes',
                actionLabel: 'View map',
                onAction: () {},
              ),
              const SizedBox(height: 12),
              const _NearbyClassesPlaceholder(),
            ],
          );
        },
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.parentName});

  final String parentName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning ☀️',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hi, $parentName 👋',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'What would you like to explore today?',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}

class _NearbyClassesPlaceholder extends StatelessWidget {
  const _NearbyClassesPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.secondaryMint.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.map_outlined,
            size: 28,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(height: 6),
          Text(
            'Map preview coming soon',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
