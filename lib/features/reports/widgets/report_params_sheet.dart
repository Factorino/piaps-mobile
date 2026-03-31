import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/report_provider.dart';

class ReportParamsSheet extends ConsumerStatefulWidget {
  const ReportParamsSheet({super.key});

  @override
  ConsumerState<ReportParamsSheet> createState() => _ReportParamsSheetState();
}

class _ReportParamsSheetState extends ConsumerState<ReportParamsSheet> {
  late ReportType _type;
  String? _employeeId;
  String? _departmentId;
  String? _dateFrom;
  String? _dateTo;
  PayrollStatus? _status;

  @override
  void initState() {
    super.initState();
    final params = ref.read(reportParamsProvider);
    _type = params.type;
    _employeeId = params.employeeId;
    _departmentId = params.departmentId;
    _dateFrom = params.dateFrom;
    _dateTo = params.dateTo;
    _status = params.status;
  }

  void _apply() {
    ref.read(reportParamsProvider.notifier).state = ReportParams(
      type: _type,
      employeeId: _employeeId,
      departmentId: _departmentId,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      status: _status,
    );
    ref.read(reportResultProvider.notifier).clear();
    Navigator.pop(context);
  }

  Future<void> _pickDate(bool isFrom) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('ru', 'RU'),
    );
    if (picked != null) {
      final str =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        if (isFrom) {
          _dateFrom = str;
        } else {
          _dateTo = str;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isEmployeeRole = user?.isEmployee ?? false;

    final employees = ref.watch(employeesProvider);
    final departments = ref.watch(departmentsProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    const Text(
                      'Параметры отчёта',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _apply,
                      child: const Text('Применить'),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // ── Report type ──
                    _SectionLabel('Тип отчёта'),
                    const SizedBox(height: 8),
                    _SegmentedSelect<ReportType>(
                      value: _type,
                      options: const [
                        (ReportType.summary, 'Сводный'),
                        (ReportType.department, 'Отделение'),
                        (ReportType.employee, 'Сотрудник'),
                      ],
                      onChanged: isEmployeeRole
                          ? null
                          : (v) => setState(() {
                                _type = v;
                              }),
                    ),
                    if (isEmployeeRole) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Доступен только отчёт по сотруднику',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // ── Employee select ──
                    if (_type == ReportType.employee) ...[
                      _SectionLabel('Сотрудник'),
                      const SizedBox(height: 8),
                      employees.when(
                        data: (list) {
                          final locked =
                              isEmployeeRole && user?.employeeId != null;
                          return _DropdownField<String>(
                            value: _employeeId,
                            hint: 'Выберите сотрудника',
                            enabled: !locked,
                            items: list.map((e) {
                              return DropdownMenuItem(
                                value: e.id,
                                child: Text(
                                  '${e.lastName} ${e.firstName}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: locked
                                ? null
                                : (v) => setState(() => _employeeId = v),
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const Text('Ошибка загрузки'),
                      ),
                      if (isEmployeeRole && user?.employeeId != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Привязан к вашему аккаунту',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],

                    // ── Department select ──
                    if (_type == ReportType.department) ...[
                      _SectionLabel('Отделение'),
                      const SizedBox(height: 8),
                      departments.when(
                        data: (list) {
                          return _DropdownField<String>(
                            value: _departmentId,
                            hint: 'Выберите отделение',
                            items: list.map((d) {
                              return DropdownMenuItem(
                                value: d.id,
                                child: Text(
                                  d.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (v) =>
                                setState(() => _departmentId = v),
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const Text('Ошибка загрузки'),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ── Period ──
                    _SectionLabel('Период'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _DateField(
                            label: 'С',
                            value: _dateFrom,
                            onTap: () => _pickDate(true),
                            onClear: () =>
                                setState(() => _dateFrom = null),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateField(
                            label: 'По',
                            value: _dateTo,
                            onTap: () => _pickDate(false),
                            onClear: () =>
                                setState(() => _dateTo = null),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Status ──
                    _SectionLabel('Статус листов'),
                    const SizedBox(height: 8),
                    _DropdownField<String>(
                      value: _status?.value,
                      hint: 'Все статусы',
                      items: PayrollStatus.values.map((s) {
                        return DropdownMenuItem(
                          value: s.value,
                          child: Text(s.label),
                        );
                      }).toList(),
                      onChanged: (v) {
                        setState(() {
                          _status = v != null
                              ? PayrollStatus.fromValue(v)
                              : null;
                        });
                      },
                      allowClear: true,
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Helpers ──

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF64748B),
      ),
    );
  }
}

class _SegmentedSelect<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;

  const _SegmentedSelect({
    required this.value,
    required this.options,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disabled = onChanged == null;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
      child: Opacity(
        opacity: disabled ? 0.6 : 1.0,
        child: Row(
          children: options.asMap().entries.map((entry) {
            final i = entry.key;
            final (val, label) = entry.value;
            final selected = val == value;

            return Expanded(
              child: GestureDetector(
                onTap: disabled ? null : () => onChanged?.call(val),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? (isDark
                            ? AppColors.brand900.withValues(alpha: 0.3)
                            : AppColors.brand50)
                        : Colors.transparent,
                    borderRadius: BorderRadius.horizontal(
                      left: i == 0
                          ? const Radius.circular(9)
                          : Radius.zero,
                      right: i == options.length - 1
                          ? const Radius.circular(9)
                          : Radius.zero,
                    ),
                    border: i > 0
                        ? Border(
                            left: BorderSide(
                              color:
                                  Theme.of(context).colorScheme.outline,
                            ),
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? (isDark
                              ? AppColors.brand300
                              : AppColors.brand700)
                          : null,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final bool allowClear;

  const _DropdownField({
    this.value,
    required this.hint,
    required this.items,
    this.onChanged,
    this.enabled = true,
    this.allowClear = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: DropdownButtonFormField<T>(
        value: items.any((item) => item.value == value) ? value : null,
        items: items,
        onChanged: enabled ? onChanged : null,
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: allowClear && value != null
              ? IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () => onChanged?.call(null),
                )
              : null,
        ),
        isExpanded: true,
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DateField({
    required this.label,
    this.value,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final display = value != null ? _formatShort(value!) : label;

    return GestureDetector(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          suffixIcon: value != null
              ? IconButton(
                  icon: const Icon(LucideIcons.x, size: 14),
                  onPressed: onClear,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                )
              : const Icon(LucideIcons.calendar, size: 16),
        ),
        child: Text(
          display,
          style: TextStyle(
            fontSize: 14,
            color: value == null ? Colors.grey.shade500 : null,
          ),
        ),
      ),
    );
  }

  String _formatShort(String d) {
    try {
      final dt = DateTime.parse(d);
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
    } catch (_) {
      return d;
    }
  }
}
