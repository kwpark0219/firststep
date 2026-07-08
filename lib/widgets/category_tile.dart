import 'package:flutter/material.dart';

import '../models/category.dart';
import '../theme/app_colors.dart';

const _tintColors = [
  AppColors.primaryGreen,
  AppColors.accentCoral,
  AppColors.secondaryMint,
];

/// Rounded icon tile used for category shortcuts, cycling through the
/// palette so the grid reads as varied without leaving the brand colors.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.index,
    this.onTap,
  });

  final Category category;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = _tintColors[index % _tintColors.length];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(category.icon, color: tint, size: 24),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 78,
            child: Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(fontSize: 10.5, height: 1.15),
            ),
          ),
        ],
      ),
    );
  }
}
