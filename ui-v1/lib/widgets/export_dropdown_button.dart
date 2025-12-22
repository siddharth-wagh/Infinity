import 'package:flutter/material.dart';

enum ExportAction { pdf, print, excel }

class ExportDropdownButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onDownloadPdf;
  final VoidCallback onPrint;
  final VoidCallback onExportExcel;
  final Color? backgroundColor;

  const ExportDropdownButton({
    super.key,
    required this.onDownloadPdf,
    required this.onPrint,
    required this.onExportExcel,
    this.enabled = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseColor = backgroundColor ?? const Color(0xFF1E3A8A);

    return PopupMenuButton<ExportAction>(
      enabled: enabled,
      tooltip: 'Export',
      onSelected: (action) {
        switch (action) {
          case ExportAction.pdf:
            onDownloadPdf();
            break;
          case ExportAction.print:
            onPrint();
            break;
          case ExportAction.excel:
            onExportExcel();
            break;
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: ExportAction.pdf,
          child: Text('Download PDF'),
        ),
        PopupMenuItem(
          value: ExportAction.print,
          child: Text('Print'),
        ),
        PopupMenuItem(
          value: ExportAction.excel,
          child: Text('Export Excel'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? baseColor : baseColor.withOpacity(0.4),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            if (enabled)
              BoxShadow(
                color: baseColor.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '📄',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              'Export',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}






















