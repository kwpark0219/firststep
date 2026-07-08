import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class _NavItem {
  const _NavItem({
    required this.label,
    required this.outlinedIcon,
    required this.filledIcon,
  });

  final String label;
  final IconData outlinedIcon;
  final IconData filledIcon;
}

const _navItems = [
  _NavItem(
    label: 'Home',
    outlinedIcon: Icons.home_outlined,
    filledIcon: Icons.home_rounded,
  ),
  _NavItem(
    label: 'Explore',
    outlinedIcon: Icons.search_rounded,
    filledIcon: Icons.search_rounded,
  ),
  _NavItem(
    label: 'Bookings',
    outlinedIcon: Icons.calendar_today_outlined,
    filledIcon: Icons.calendar_month_rounded,
  ),
  _NavItem(
    label: 'Messages',
    outlinedIcon: Icons.chat_bubble_outline_rounded,
    filledIcon: Icons.chat_bubble_rounded,
  ),
  _NavItem(
    label: 'Profile',
    outlinedIcon: Icons.person_outline_rounded,
    filledIcon: Icons.person_rounded,
  ),
];

/// Bottom tab bar matching the mockup: the active tab's icon sits inside a
/// filled green pill, everything else stays as flat gray outline icons.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _navItems.length; i++)
                Expanded(
                  child: _NavButton(
                    item: _navItems[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryGreen : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              selected ? item.filledIcon : item.outlinedIcon,
              size: 22,
              color: selected ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
