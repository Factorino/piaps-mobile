import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/theme/app_theme.dart';

class EmployeeReportView extends StatelessWidget {
  final EmployeePayrollReportData data;
  const EmployeeReportView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          data.employeeFullName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${data.departmentName} · ${data.positionName} · Оклад: ${formatMoney(data.baseSalary)}',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 16),

        // Stats
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Начислено',
                value: formatMoney(data.totalAccruals),
                variant: StatVariant.green,
              ),
            ),
            const SizedBox(width: 8),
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

        // Sheets
        ...data.sheets.map((s) => _SheetCard(sheet: s)),
      ],
    );
  }
}

class _SheetCard extends StatelessWidget {
  final PayrollSheetReportData sheet;
  const _SheetCard({required this.sheet});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatPeriod(sheet.period),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  formatMoney(sheet.netSalary),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),

            // Records
            if (sheet.records.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...sheet.records.map((r) {
                final isAccrual =
                    r.payrollType == PayrollItemType.accrual;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: isDark
                              ? AppColors.borderDark.withValues(alpha: 0.5)
                              : AppColors.borderLight.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            r.payrollItemName,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            r.payrollType.label,
                            style: TextStyle(
                              fontSize: 11,
                              color: isAccrual
                                  ? AppColors.emerald600
                                  : AppColors.red600,
                            ),
                          ),
                        ),
                        Text(
                          formatMoney(r.amount),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
