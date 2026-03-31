import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/report_provider.dart';
import '../widgets/report_params_sheet.dart';
import '../widgets/summary_report_view.dart';
import '../widgets/department_report_view.dart';
import '../widgets/employee_report_view.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    // Если роль "Сотрудник" — ставим тип и employee_id сразу
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null && user.isEmployee) {
        ref.read(reportParamsProvider.notifier).state = ReportParams(
          type: ReportType.employee,
          employeeId: user.employeeId,
        );
      }
    });
  }

  Future<void> _download(ReportFormat format) async {
    final params = ref.read(reportParamsProvider);
    if (!params.canSubmit) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скачивание...')),
    );

    final file = await ref
        .read(reportResultProvider.notifier)
        .downloadReport(params, format);

    if (file != null && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Файл скачан'),
          action: SnackBarAction(
            label: 'Открыть',
            onPressed: () => OpenFilex.open(file.path),
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка скачивания')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = ref.watch(reportParamsProvider);
    final result = ref.watch(reportResultProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Отчёты'),
        automaticallyImplyLeading: false,
        actions: [
          // Download buttons
          IconButton(
            icon: const Icon(LucideIcons.fileDown, size: 20),
            tooltip: 'Скачать PDF',
            onPressed: params.canSubmit
                ? () => _download(ReportFormat.pdf)
                : null,
          ),
          IconButton(
            icon: const Icon(LucideIcons.sheet, size: 20),
            tooltip: 'Скачать Excel',
            onPressed: params.canSubmit
                ? () => _download(ReportFormat.excel)
                : null,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Params bar
          _ParamsBar(params: params),

          // Divider
          const Divider(height: 1),

          // Content
          Expanded(
            child: result.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : result.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.alertCircle,
                              size: 40,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              result.error!,
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : result.data == null
                        ? _EmptyState()
                        : _buildReport(params.type, result.data),
          ),
        ],
      ),
    );
  }

  Widget _buildReport(ReportType type, dynamic data) {
    switch (type) {
      case ReportType.summary:
        return SummaryReportView(
          data: data as PayrollSummaryReportData,
        );
      case ReportType.department:
        return DepartmentReportView(
          data: data as DepartmentPayrollReportData,
        );
      case ReportType.employee:
        return EmployeeReportView(
          data: data as EmployeePayrollReportData,
        );
    }
  }
}

// ── Params bar ──

class _ParamsBar extends ConsumerWidget {
  final ReportParams params;
  const _ParamsBar({required this.params});

  String get _typeLabel {
    switch (params.type) {
      case ReportType.summary:
        return 'Сводный';
      case ReportType.department:
        return 'По отделению';
      case ReportType.employee:
        return 'По сотруднику';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Theme.of(context).cardTheme.color,
      child: Row(
        children: [
          // Report type chip
          _Chip(
            label: _typeLabel,
            icon: LucideIcons.fileBarChart,
          ),
          const SizedBox(width: 8),

          // Period chip
          if (params.dateFrom != null || params.dateTo != null)
            _Chip(
              label: _periodLabel(params),
              icon: LucideIcons.calendar,
            ),

          const Spacer(),

          // Settings button
          _ActionButton(
            icon: LucideIcons.slidersHorizontal,
            onTap: () => _openParams(context, ref),
          ),
          const SizedBox(width: 8),

          // Run button
          _ActionButton(
            icon: LucideIcons.play,
            primary: true,
            onTap: params.canSubmit
                ? () {
                    ref
                        .read(reportResultProvider.notifier)
                        .fetchReport(params);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  String _periodLabel(ReportParams p) {
    final parts = <String>[];
    if (p.dateFrom != null) parts.add('с ${_shortDate(p.dateFrom!)}');
    if (p.dateTo != null) parts.add('по ${_shortDate(p.dateTo!)}');
    return parts.join(' ');
  }

  String _shortDate(String d) {
    try {
      final dt = DateTime.parse(d);
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}';
    } catch (_) {
      return d;
    }
  }

  void _openParams(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ReportParamsSheet(),
    );
  }
}

// ── Chip ──

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _Chip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.brand900.withValues(alpha: 0.2)
            : AppColors.brand50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: isDark ? AppColors.brand300 : AppColors.brand700,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.brand300 : AppColors.brand700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action button ──

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final bool primary;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    this.primary = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? AppColors.brand600 : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: primary
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
          child: Icon(
            icon,
            size: 18,
            color: primary
                ? Colors.white
                : (onTap == null ? Colors.grey.shade400 : null),
          ),
        ),
      ),
    );
  }
}

// ── Empty state ──

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.fileText, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Выберите параметры и нажмите ▶',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
