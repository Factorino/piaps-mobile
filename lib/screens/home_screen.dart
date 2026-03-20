import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/role_utils.dart';
import 'reports/employee_report_screen.dart';
import 'reports/department_report_screen.dart';
import 'reports/summary_report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isAccountantPlus =
        user != null && UserRole.isAtLeastAccountant(user.role);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Зарплата клиники'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text((user?.username ?? '?')[0].toUpperCase()),
              ),
              title: Text(user?.username ?? '—'),
              subtitle: Text(UserRole.label(user?.role ?? 0)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Отчёты',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _ReportTile(
            icon: Icons.person,
            title: 'Отчёт по работнику',
            subtitle: 'Зарплата конкретного сотрудника',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EmployeeReportScreen()),
            ),
          ),
          if (isAccountantPlus) ...[
            _ReportTile(
              icon: Icons.business,
              title: 'Отчёт по отделению',
              subtitle: 'Зарплата всех сотрудников отделения',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DepartmentReportScreen(),
                ),
              ),
            ),
            _ReportTile(
              icon: Icons.analytics,
              title: 'Сводный отчёт',
              subtitle: 'Итоги по всей клинике',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SummaryReportScreen()),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ReportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          size: 32,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
