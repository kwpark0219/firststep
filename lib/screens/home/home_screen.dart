import 'package:flutter/material.dart';

import '../../data/fake_data.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/teacher_card.dart';
import '../teacher_profile/teacher_profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const _HomeHeader(),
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
              for (var i = 0; i < categories.length; i++)
                CategoryTile(category: categories[i], index: i),
            ],
          ),
          const SizedBox(height: 12),
          SectionHeader(
            title: 'Recommended for $currentParentName',
            actionLabel: 'View all',
            onAction: () {},
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recommendedTeachers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final teacher = recommendedTeachers[index];
                return SizedBox(
                  width: 320,
                  child: TeacherCard(
                    teacher: teacher,
                    onTap: () => TeacherProfileScreen.open(context, teacher),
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
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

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
                'Hi, $currentParentName 👋',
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
