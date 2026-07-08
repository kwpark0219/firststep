import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/repositories/conversation_repository.dart';
import '../../models/review.dart';
import '../../models/teacher.dart';
import '../../theme/app_colors.dart';
import '../../widgets/section_header.dart';
import '../booking/booking_screen.dart';
import '../messages/conversation_screen.dart';

const _reviewPreviewCount = 3;

const _profileTabs = [
  (icon: Icons.info_outline_rounded, label: 'About'),
  (icon: Icons.school_outlined, label: 'Experience'),
  (icon: Icons.workspace_premium_outlined, label: 'Certificates'),
  (icon: Icons.star_outline_rounded, label: 'Reviews'),
  (icon: Icons.event_available_outlined, label: 'Availability'),
];

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key, required this.teacher});

  final Teacher teacher;

  static Future<void> open(BuildContext context, Teacher teacher) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TeacherProfileScreen(teacher: teacher)),
    );
  }

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  bool _isFavorite = false;

  Future<void> _shareTeacher() async {
    final teacher = widget.teacher;
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Check out ${teacher.name} on FirstStep — ${teacher.subject} '
            'classes, ${teacher.priceLabel}.',
      ),
    );
  }

  void _showAllReviews() {
    final teacher = widget.teacher;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Text(
              'Parent Reviews',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            for (final review in teacher.reviews) ...[
              _ReviewCard(review: review),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openChat() async {
    try {
      final conversation = await ConversationRepository.findOrCreateForTeacher(
        widget.teacher,
      );
      if (mounted) ConversationScreen.open(context, conversation);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not start chat. $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final teacher = widget.teacher;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _ProfileHeader(
            teacher: teacher,
            isFavorite: _isFavorite,
            onToggleFavorite: () =>
                setState(() => _isFavorite = !_isFavorite),
            onShare: _shareTeacher,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      teacher.name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (teacher.verified) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primaryGreen,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.accentCoral,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${teacher.rating} (${teacher.reviewCount} reviews)',
                      style: textTheme.bodyMedium,
                    ),
                    const Spacer(),
                    if (teacher.verified) const _VerifiedBadge(),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InfoBadge(
                      icon: Icons.menu_book_rounded,
                      label: teacher.subject,
                    ),
                    _InfoBadge(
                      icon: Icons.child_care_rounded,
                      label: teacher.ageRange,
                    ),
                    _InfoBadge(
                      icon: Icons.home_rounded,
                      label: teacher.locationType.label,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  teacher.priceLabel,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => BookingScreen.open(context, teacher),
                        child: const Text('Book Trial'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _openChat,
                        child: const Text('Chat'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _ProfileTabStrip(),
                const SizedBox(height: 24),
                SectionHeader(title: 'About ${teacher.name}'),
                const SizedBox(height: 10),
                _ExpandableBio(bio: teacher.bio),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Parent Reviews',
                  actionLabel: teacher.reviews.length > _reviewPreviewCount
                      ? 'See all'
                      : null,
                  onAction: _showAllReviews,
                ),
                const SizedBox(height: 12),
                for (final review in teacher.reviews.take(_reviewPreviewCount)) ...[
                  _ReviewCard(review: review),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.teacher,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onShare,
  });

  final Teacher teacher;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
            child: Container(
              color: AppColors.secondaryMint.withValues(alpha: 0.4),
            ),
          ),
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.charcoal.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HeaderIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Row(
                    children: [
                      _HeaderIconButton(
                        icon: Icons.share_rounded,
                        onTap: onShare,
                      ),
                      const SizedBox(width: 10),
                      _HeaderIconButton(
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isFavorite ? AppColors.accentCoral : null,
                        onTap: onToggleFavorite,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: iconColor ?? AppColors.charcoal),
      ),
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Verified Teacher',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primaryGreen),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _ProfileTabStrip extends StatelessWidget {
  const _ProfileTabStrip();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < _profileTabs.length; i++)
          _ProfileTabItem(
            icon: _profileTabs[i].icon,
            label: _profileTabs[i].label,
            selected: i == 0,
          ),
      ],
    );
  }
}

class _ProfileTabItem extends StatelessWidget {
  const _ProfileTabItem({
    required this.icon,
    required this.label,
    required this.selected,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryGreen : AppColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryGreen.withValues(alpha: 0.12)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _ExpandableBio extends StatefulWidget {
  const _ExpandableBio({required this.bio});

  final String bio;

  @override
  State<_ExpandableBio> createState() => _ExpandableBioState();
}

class _ExpandableBioState extends State<_ExpandableBio> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.bio,
          maxLines: _expanded ? null : 3,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded ? 'See less' : 'See more',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                size: 15,
                color: AppColors.accentCoral,
              ),
              const SizedBox(width: 2),
              Text(review.rating.toString(), style: textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            review.comment,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            review.timeLabel,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
