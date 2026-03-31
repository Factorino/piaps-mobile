import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isDark = ref.watch(themeProvider);

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Личный кабинет'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User info card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.brand900.withValues(alpha: 0.3)
                          : AppColors.brand100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      LucideIcons.user,
                      size: 32,
                      color: isDark ? AppColors.brand400 : AppColors.brand600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.username,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.brand900.withValues(alpha: 0.2)
                          : AppColors.brand50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user.role.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color:
                            isDark ? AppColors.brand300 : AppColors.brand700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Info rows
                  _InfoRow(
                    icon: LucideIcons.hash,
                    label: 'ID пользователя',
                    value: user.id,
                    mono: true,
                  ),
                  if (user.employeeId != null) ...[
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: LucideIcons.briefcase,
                      label: 'ID сотрудника',
                      value: user.employeeId!,
                      mono: true,
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Theme toggle
          Card(
            child: ListTile(
              leading: Icon(
                isDark ? LucideIcons.sun : LucideIcons.moon,
                size: 20,
                color: Colors.grey.shade500,
              ),
              title: Text(
                isDark ? 'Светлая тема' : 'Тёмная тема',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Switch.adaptive(
                value: isDark,
                onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
                activeColor: AppColors.brand600,
              ),
              onTap: () => ref.read(themeProvider.notifier).toggle(),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Logout
          Card(
            child: ListTile(
              leading: const Icon(
                LucideIcons.logOut,
                size: 20,
                color: AppColors.red500,
              ),
              title: const Text(
                'Выйти',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.red500,
                ),
              ),
              onTap: () => ref.read(authProvider.notifier).logout(),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool mono;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade400),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: mono ? 12 : 14,
                  fontWeight: mono ? FontWeight.w400 : FontWeight.w500,
                  fontFamily: mono ? 'monospace' : null,
                  color: mono ? Colors.grey.shade500 : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
