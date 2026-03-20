import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PeriodPicker extends StatelessWidget {
  final DateTime? from;
  final DateTime? to;
  final ValueChanged<DateTime?> onFromChanged;
  final ValueChanged<DateTime?> onToChanged;

  const PeriodPicker({
    super.key,
    this.from,
    this.to,
    required this.onFromChanged,
    required this.onToChanged,
  });

  Future<void> _pick(
    BuildContext ctx,
    DateTime? current,
    ValueChanged<DateTime?> onChanged,
  ) async {
    final picked = await showDatePicker(
      context: ctx,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('ru'),
    );
    if (picked != null) onChanged(picked);
  }

  String _fmt(DateTime? d) =>
      d != null ? DateFormat('dd.MM.yyyy').format(d) : 'Не выбрано';

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DateChip(
            label: 'С',
            value: _fmt(from),
            onTap: () => _pick(context, from, onFromChanged),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DateChip(
            label: 'По',
            value: _fmt(to),
            onTap: () => _pick(context, to, onToChanged),
          ),
        ),
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateChip({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        child: Text(value),
      ),
    );
  }
}
