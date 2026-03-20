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

class SummaryReportScreen extends StatefulWidget {
  const SummaryReportScreen({super.key});

  @override
  State<SummaryReportScreen> createState() => _SummaryReportScreenState();
}

class _SummaryReportScreenState extends State<SummaryReportScreen> {
  DateTime? _from;
  DateTime? _to;
  PayrollStatus? _status;

  String _fmtDate(DateTime? d) =>
      d != null ? DateFormat('yyyy-MM-dd').format(d) : '';

  Future<void> _fetch({ReportFormat? format}) async {
    final req = SummaryReportRequest(
      period: DateBetween(
        valueFrom: _from != null ? _fmtDate(_from) : null,
        valueTo: _to != null ? _fmtDate(_to) : null,
      ),
      status: _status,
      reportFormat: format,
    );
    final rp = context.read<ReportProvider>();
    final ok = await rp.fetchSummaryReport(req);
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
      appBar: AppBar(title: const Text('Сводный отчёт')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
          if (rp.summaryData != null) ...[
            const SizedBox(height: 24),
            _SummaryDataView(data: rp.summaryData!),
          ],
        ],
      ),
    );
  }
}

class _SummaryDataView extends StatelessWidget {
  final PayrollSummaryReportData data;
  const _SummaryDataView({required this.data});

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.periodFrom != null || data.periodTo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Период: ${data.periodFrom ?? '…'} — ${data.periodTo ?? '…'}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 16,
            columns: const [
              DataColumn(label: Text('Отделение')),
              DataColumn(label: Text('Сотр.'), numeric: true),
              DataColumn(label: Text('Оклады'), numeric: true),
              DataColumn(label: Text('Начисл.'), numeric: true),
              DataColumn(label: Text('Удерж.'), numeric: true),
              DataColumn(label: Text('К выплате'), numeric: true),
            ],
            rows: data.departments
                .map(
                  (d) => DataRow(
                    cells: [
                      DataCell(Text(d.departmentName)),
                      DataCell(Text('${d.employeeCount}')),
                      DataCell(Text(nf.format(d.totalBaseSalary))),
                      DataCell(Text(nf.format(d.totalAccruals))),
                      DataCell(Text(nf.format(d.totalDeductions))),
                      DataCell(Text(nf.format(d.totalNetSalary))),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(height: 32),
        _Row(
          'Всего работников',
          data.totalEmployeeCount.toDouble(),
          nf,
          isCount: true,
        ),
        _Row('Оклады итого', data.grandTotalBaseSalary, nf),
        _Row('Начислено итого', data.grandTotalAccruals, nf),
        _Row('Удержано итого', data.grandTotalDeductions, nf),
        _Row('К выплате итого', data.grandTotalNetSalary, nf, bold: true),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final double value;
  final NumberFormat nf;
  final bool bold;
  final bool isCount;
  const _Row(
    this.label,
    this.value,
    this.nf, {
    this.bold = false,
    this.isCount = false,
  });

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
          Text(isCount ? '${value.toInt()}' : nf.format(value), style: style),
        ],
      ),
    );
  }
}
