import 'package:flutter/material.dart';
import '../models/report_request.dart';

class StatusFilter extends StatelessWidget {
  final PayrollStatus? selected;
  final ValueChanged<PayrollStatus?> onChanged;

  const StatusFilter({super.key, this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Все'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
          ...PayrollStatus.values.map(
                (s) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(s.label),
                selected: selected == s,
                onSelected: (_) => onChanged(s),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
