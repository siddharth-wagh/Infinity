import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Conditional import for web-only dart:js
import 'export_service_stub.dart'
    if (dart.library.js) 'export_service_web.dart' as web_export;

/// Helper service that bridges Flutter (Dart) with the browser based export utilities
/// implemented via jsPDF, pdfMake and SheetJS (see web/export_helpers.js).
class ExportService {
  static void downloadPdf(
    BuildContext context,
    String sectionName,
    List<String> headers,
    List<List<String>> rows,
  ) {
    _invokeJs(context, 'exportToPdf', sectionName, headers, rows);
  }

  static void printData(
    BuildContext context,
    String sectionName,
    List<String> headers,
    List<List<String>> rows,
  ) {
    _invokeJs(context, 'printDataSet', sectionName, headers, rows);
  }

  static void exportExcel(
    BuildContext context,
    String sectionName,
    List<String> headers,
    List<List<String>> rows,
  ) {
    _invokeJs(context, 'exportToExcel', sectionName, headers, rows);
  }

  static void _invokeJs(
    BuildContext context,
    String method,
    String sectionName,
    List<String> headers,
    List<List<String>> rows,
  ) {
    if (!kIsWeb) {
      debugPrint('ExportService: $method is only supported on Flutter web builds.');
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        const SnackBar(content: Text('Export is only available on the web.')),
      );
      return;
    }

    try {
      final encodedHeaders = jsonEncode(headers);
      final encodedRows = jsonEncode(rows);
      web_export.invokeJsMethod(method, sectionName, encodedHeaders, encodedRows);
    } catch (e) {
      debugPrint('ExportService: Error invoking $method => $e');
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(content: Text('Unable to export: $e')),
      );
    }
  }
}

