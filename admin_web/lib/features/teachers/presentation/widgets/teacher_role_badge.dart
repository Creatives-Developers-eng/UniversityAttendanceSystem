import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

enum TeacherRole { theoretical, practical }

class TeacherRoleBadge extends StatelessWidget {
  final TeacherRole role;

  const TeacherRoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    switch (role) {
      case TeacherRole.theoretical:
        badgeColor = AdminTheme.secondary;
        badgeText = 'نظري';
        badgeIcon = Icons.menu_book_rounded;
        break;
      case TeacherRole.practical:
        badgeColor = AdminTheme.warning;
        badgeText = 'عملي';
        badgeIcon = Icons.science_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AdminTheme.spacingSM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badgeIcon, size: 14, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            badgeText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}
