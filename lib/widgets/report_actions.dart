import 'package:flutter/material.dart';

class ReportActions extends StatelessWidget {
  final bool loading;
  final VoidCallback onShowOnScreen;
  final VoidCallback onDownloadPdf;
  final VoidCallback onDownloadExcel;

  const ReportActions({
    super.key,
    required this.loading,
    required this.onShowOnScreen,
    required this.onDownloadPdf,
    required this.onDownloadExcel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: loading ? null : onShowOnScreen,
          icon: const Icon(Icons.visibility),
          label: const Text('Показать на экране'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: loading ? null : onDownloadPdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('PDF'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: loading ? null : onDownloadExcel,
                icon: const Icon(Icons.table_chart),
                label: const Text('Excel'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
