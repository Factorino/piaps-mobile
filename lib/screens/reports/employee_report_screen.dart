import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import '../../models/api_error.dart';
import '../../models/directory.dart';
import '../../models/report_request.dart';
import '../../models/report_response.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/directory_service.dart';
import '../../utils/role_utils.dart';
import '../../widgets/period_picker.dart';
import '../../widgets/report_actions.dart';
import '../../widgets/status_filter.dart';

class EmployeeReportScreen extends StatefulWidget {
  const EmployeeReportScreen({super.key});

  @override
  State<EmployeeReportScreen> createState() => _EmployeeReportScreenState();
}

class _EmployeeReportScreenState extends State<EmployeeReportScreen> {
  DateTime? _from;
  DateTime? _to;
  PayrollStatus? _status;

  String? _selectedEmployeeId;
  List<EmployeeView> _employees = [];
  bool _employeesLoading = true;
  String? _employeesError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    final isEmployee = user != null && !UserRole.isAtLeastAccountant(user.role);
    if (isEmployee) {
      _selectedEmployeeId = user.employeeId;
      _employeesLoading = false;
    } else {
      _loadEmployees();
    }
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _employeesLoading = true;
      _employeesError = null;
    });
    try {
      final service = context.read<DirectoryService>();
      final employees = await service.fetchAllEmployees();
      if (!mounted) return;
      setState(() {
        _employees = employees;
        _employeesLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _employeesLoading = false;
        _employeesError = e.error.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _employeesLoading = false;
        _employeesError = 'Ошибка загрузки списка работников: $e';
      });
    }
  }

  String _fmtDate(DateTime? d) =>
      d != null ? DateFormat('yyyy-MM-dd').format(d) : '';

  Future<void> _fetch({ReportFormat? format}) async {
    if (_selectedEmployeeId == null || _selectedEmployeeId!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Выберите работника')));
      return;
    }
    final req = EmployeeReportRequest(
      employeeId: _selectedEmployeeId!,
      period: DateBetween(
        valueFrom: _from != null ? _fmtDate(_from) : null,
        valueTo: _to != null ? _fmtDate(_to) : null,
      ),
      status: _status,
      reportFormat: format,
    );
    final rp = context.read<ReportProvider>();
    final ok = await rp.fetchEmployeeReport(req);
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
    final auth = context.watch<AuthProvider>();
    final rp = context.watch<ReportProvider>();
    final isEmployee =
        auth.user != null && !UserRole.isAtLeastAccountant(auth.user!.role);

    return Scaffold(
      appBar: AppBar(title: const Text('Отчёт по работнику')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildEmployeeSelector(isEmployee),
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
          if (rp.employeeData != null) ...[
            const SizedBox(height: 24),
            _EmployeeDataView(data: rp.employeeData!),
          ],
        ],
      ),
    );
  }

  Widget _buildEmployeeSelector(bool isEmployee) {
    if (isEmployee) {
      final user = context.read<AuthProvider>().user;
      if (user == null || user.employeeId == null) {
        return const Card(
          child: ListTile(
            leading: Icon(Icons.warning_amber, color: Colors.orange),
            title: Text('Работник не привязан'),
            subtitle: Text(
              'К вашей учётной записи не привязан работник. '
              'Обратитесь к администратору.',
            ),
          ),
        );
      }
      return DropdownButtonFormField<String>(
        value: _selectedEmployeeId,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Работник',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.person),
        ),
        items: [
          DropdownMenuItem<String>(
            value: user.employeeId,
            child: Text(user.username),
          ),
        ],
        onChanged: null,
      );
    }

    if (_employeesLoading) {
      return const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Загрузка списка работников…'),
        ],
      );
    }

    if (_employeesError != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              _employeesError!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEmployees,
          ),
        ],
      );
    }

    return DropdownButtonFormField<String>(
      value: _selectedEmployeeId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Работник',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person_search),
      ),
      items: _employees
          .map(
            (e) => DropdownMenuItem<String>(
              value: e.id,
              child: Text(e.fullName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedEmployeeId = value),
      hint: const Text('Выберите работника'),
    );
  }
}

class _EmployeeDataView extends StatelessWidget {
  final EmployeePayrollReportData data;
  const _EmployeeDataView({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nf = NumberFormat.currency(locale: 'ru_RU', symbol: '₽');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.employeeFullName,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text('Код: ${data.employeeCode}'),
                  const SizedBox(height: 4),
                  Text('Должность: ${data.positionName}'),
                  const SizedBox(height: 4),
                  Text('Отдел: ${data.departmentName}'),
                  const SizedBox(height: 4),
                  Text('Оклад: ${nf.format(data.baseSalary)}'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...data.sheets.map((sheet) => _SheetCard(sheet: sheet, nf: nf)),
        const Divider(height: 32),
        _TotalRow('Начислено итого', data.totalAccruals, nf),
        _TotalRow('Удержано итого', data.totalDeductions, nf),
        _TotalRow('К выплате итого', data.totalNetSalary, nf, bold: true),
      ],
    );
  }
}

class _SheetCard extends StatelessWidget {
  final PayrollSheet sheet;
  final NumberFormat nf;
  const _SheetCard({required this.sheet, required this.nf});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Период: ${sheet.period}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(2),
              },
              children: [
                const TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Статья',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text('Тип', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      'Сумма',
                      textAlign: TextAlign.end,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                ...sheet.records.map(
                  (r) => TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          r.payrollItemName,
                          overflow: TextOverflow.visible,
                          maxLines: null,
                          softWrap: true,
                        ),
                      ),
                      Text(
                        r.payrollType == 'accrual' ? 'Начисл.' : 'Удерж.',
                        style: TextStyle(
                          color: r.payrollType == 'accrual'
                              ? Colors.green
                              : Colors.red,
                          fontSize: 12,
                        ),
                      ),
                      Text(nf.format(r.amount), textAlign: TextAlign.end),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Начислено:'),
                    Text(nf.format(sheet.accrualsSum)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Удержано:'),
                    Text(nf.format(sheet.deductionsSum)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'К выплате:',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      nf.format(sheet.netSalary),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final NumberFormat nf;
  final bool bold;
  const _TotalRow(this.label, this.value, this.nf, {this.bold = false});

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
