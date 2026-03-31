import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum StatVariant { neutral, green, red, blue }

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final StatVariant variant;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.variant = StatVariant.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg;
    switch (variant) {
      case StatVariant.green:
        bg = isDark ? AppColors.emerald900_20 : AppColors.emerald50;
      case StatVariant.red:
        bg = isDark ? AppColors.red900_20 : AppColors.red50;
      case StatVariant.blue:
        bg = isDark ? AppColors.blue900_20 : AppColors.blue50;
      case StatVariant.neutral:
        bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
