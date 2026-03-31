import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/theme/app_theme.dart';

class DepartmentReportView extends StatelessWidget {
  final DepartmentPayrollReportData data;
  const DepartmentReportView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Отчёт: ${data.departmentName}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),

        // Stats
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Сотрудников',
                value: data.employeeCount.toString(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'Начислено',
                value: formatMoney(data.totalAccruals),
                variant: StatVariant.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Удержано',
                value: formatMoney(data.totalDeductions),
                variant: StatVariant.red,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'К выплате',
                value: formatMoney(data.totalNetSalary),
                variant: StatVariant.blue,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Employees list
        ...data.employees.map((e) => _EmployeeCard(employee: e)),
      ],
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final EmployeePayrollSummary employee;
  const _EmployeeCard({required this.employee});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              employee.employeeFullName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              employee.positionName,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _MiniStat(
                  label: 'Оклад',
                  value: formatMoney(employee.baseSalary),
                ),
                _MiniStat(
                  label: 'Начисл.',
                  value: formatMoney(employee.accrualsSum),
                  color: AppColors.emerald600,
                ),
                _MiniStat(
                  label: 'Удерж.',
                  value: formatMoney(employee.deductionsSum),
                  color: AppColors.red600,
                ),
                _MiniStat(
                  label: 'Итого',
                  value: formatMoney(employee.netSalary),
                  bold: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool bold;

  const _MiniStat({
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
