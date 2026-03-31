import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/theme/app_theme.dart';

class SummaryReportView extends StatelessWidget {
  final PayrollSummaryReportData data;
  const SummaryReportView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Сводный отчёт',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),

        // Stats
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Сотрудников',
                value: data.totalEmployeeCount.toString(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'Начислено',
                value: formatMoney(data.grandTotalAccruals),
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
                value: formatMoney(data.grandTotalDeductions),
                variant: StatVariant.red,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'К выплате',
                value: formatMoney(data.grandTotalNetSalary),
                variant: StatVariant.blue,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Table
        Card(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 44,
                columnSpacing: 16,
                horizontalMargin: 12,
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
                columns: const [
                  DataColumn(label: Text('Отделение')),
                  DataColumn(label: Text('Сотр.'), numeric: true),
                  DataColumn(label: Text('Начислено'), numeric: true),
                  DataColumn(label: Text('Удержано'), numeric: true),
                  DataColumn(label: Text('К выплате'), numeric: true),
                ],
                rows: data.departments.map((d) {
                  return DataRow(cells: [
                    DataCell(Text(
                      d.departmentName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    )),
                    DataCell(Text(
                      d.employeeCount.toString(),
                      style: const TextStyle(fontSize: 13),
                    )),
                    DataCell(Text(
                      formatMoney(d.totalAccruals),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.emerald600,
                      ),
                    )),
                    DataCell(Text(
                      formatMoney(d.totalDeductions),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.red600,
                      ),
                    )),
                    DataCell(Text(
                      formatMoney(d.totalNetSalary),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    )),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
