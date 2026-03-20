import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import '../../models/report_request.dart';
import '../../models/report_response.dart';
import '../../providers/report_provider.dart';
import '../../widgets/period_picker.dart';
import '../../widgets/report_actions.dart';
import '../../widgets/status_filter.dart';

class DepartmentReportScreen extends StatefulWidget {
  const DepartmentReportScreen({super.key});

  @override
  State<DepartmentReportScreen> createState() => _DepartmentReportScreenState();
}

class _DepartmentReportScreenState extends State<DepartmentReportScreen> {
  DateTime? _from;
  DateTime? _to;
  PayrollStatus? _status;
  final _deptIdCtrl = TextEditingController();

  @override
  void dispose() {
    _deptIdCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime? d) =>
      d != null ? DateFormat('yyyy-MM-dd').format(d) : '';

  Future<void> _fetch({ReportFormat? format}) async {
    final did = _deptIdCtrl.text.trim();
    if (did.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Укажите ID отделения')));
      return;
    }
    final req = DepartmentReportRequest(
      departmentId: did,
      period: DateBetween(
        valueFrom: _from != null ? _fmtDate(_from) : null,
        valueTo: _to != null ? _fmtDate(_to) : null,
      ),
      status: _status,
      reportFormat: format,
    );
    final rp = context.read<ReportProvider>();
    final ok = await rp.fetchDepartmentReport(req);
    if (!mounted) return;
    if (!ok && rp.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(rp.error!), backgroundColor: Colors.red),
      );
    }
    if (ok && rp.lastFilePath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Файл сохранён'),
          backgroundColor: Colors.green,
        ),
      );
      OpenFile.open(rp.lastFilePath!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<ReportProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Отчёт по отделению')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _deptIdCtrl,
            decoration: const InputDecoration(
              labelText: 'Department ID (UUID)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.business),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Период',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          PeriodPicker(
            from: _from,
            to: _to,
            onFromChanged: (d) => setState(() => _from = d),
            onToChanged: (d) => setState(() => _to = d),
          ),
          const SizedBox(height: 16),
          const Text(
            'Статус',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          StatusFilter(
            selected: _status,
            onChanged: (s) => setState(() => _status = s),
          ),
          const SizedBox(height: 24),
          ReportActions(
            loading: rp.loading,
            onShowOnScreen: () => _fetch(),
            onDownloadPdf: () => _fetch(format: ReportFormat.pdf),
            onDownloadExcel: () => _fetch(format: ReportFormat.excel),
          ),
          if (rp.loading) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
          if (rp.departmentData != null) ...[
            const SizedBox(height: 24),
            _DepartmentDataView(data: rp.departmentData!),
          ],
        ],
      ),
    );
  }
}

class _DepartmentDataView extends StatelessWidget {
  final DepartmentPayrollReportData data;
  const _DepartmentDataView({required this.data});

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.departmentName, style: theme.textTheme.titleMedium),
                Text('Код: ${data.departmentCode}'),
                if (data.periodFrom != null || data.periodTo != null)
                  Text(
                    'Период: ${data.periodFrom ?? '…'} — ${data.periodTo ?? '…'}',
                  ),
                Text('Работников: ${data.employeeCount}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 16,
            columns: const [
              DataColumn(label: Text('Работник')),
              DataColumn(label: Text('Должность')),
              DataColumn(label: Text('Оклад'), numeric: true),
              DataColumn(label: Text('Начисл.'), numeric: true),
              DataColumn(label: Text('Удерж.'), numeric: true),
              DataColumn(label: Text('К выплате'), numeric: true),
            ],
            rows: data.employees
                .map(
                  (e) => DataRow(
                    cells: [
                      DataCell(
                        Text(
                          e.employeeFullName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DataCell(Text(e.positionName)),
                      DataCell(Text(nf.format(e.baseSalary))),
                      DataCell(Text(nf.format(e.accrualsSum))),
                      DataCell(Text(nf.format(e.deductionsSum))),
                      DataCell(Text(nf.format(e.netSalary))),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(height: 32),
        _Row('Оклады итого', data.totalBaseSalary, nf),
        _Row('Начислено итого', data.totalAccruals, nf),
        _Row('Удержано итого', data.totalDeductions, nf),
        _Row('К выплате итого', data.totalNetSalary, nf, bold: true),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final double value;
  final NumberFormat nf;
  final bool bold;
  const _Row(this.label, this.value, this.nf, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(nf.format(value), style: style),
        ],
      ),
    );
  }
}
