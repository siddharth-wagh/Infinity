import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../shared/indian_currency_utils.dart';

class PrintService {
  static Future<void> printCalculatorResults({
    required String title,
    required String clientName,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    required List<Map<String, dynamic>>? additionalData,
    String? description,
  }) async {
    try {
      final pdf = await _generatePDF(
        title: title,
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: additionalData,
        description: description,
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf,
        name: '${title}_${clientName}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
      );
    } catch (e) {
      debugPrint('Print error: $e');
      rethrow;
    }
  }

  static Future<Uint8List> _generatePDF({
    required String title,
    required String clientName,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    required List<Map<String, dynamic>>? additionalData,
    String? description,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(title, clientName),
            pw.SizedBox(height: 20),
            
            // Description
            if (description != null) ...[
              pw.Text(
                'Description',
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text(description),
              pw.SizedBox(height: 20),
            ],
            
            // Input Parameters
            _buildSection('Input Parameters', inputs),
            pw.SizedBox(height: 20),
            
            // Results
            _buildSection('Results', results),
            
            // Additional Data (if any)
            if (additionalData != null && additionalData.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              _buildTableSection('Detailed Analysis', additionalData),
            ],
            
            // Footer
            pw.SizedBox(height: 30),
            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(String title, String clientName) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue900,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Client: $clientName',
            style: pw.TextStyle(
              fontSize: 16,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated on: ${DateFormat('MMMM dd, yyyy at HH:mm').format(DateTime.now())}',
            style: pw.TextStyle(
              fontSize: 12,
              color: PdfColors.grey300,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSection(String title, Map<String, dynamic> data) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(3),
            },
            children: data.entries.map((entry) {
              return pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey50,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      entry.key,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(_formatValue(entry.value)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTableSection(String title, List<Map<String, dynamic>> data) {
    if (data.isEmpty) return pw.SizedBox.shrink();

    final headers = data.first.keys.toList();
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: Map.fromIterable(
              headers,
              key: (header) => header,
              value: (header) => const pw.FlexColumnWidth(1),
            ),
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.blue100,
                ),
                children: headers.map((header) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                      header,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),
              // Data rows
              ...data.map((row) {
                return pw.TableRow(
                  children: headers.map((header) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(_formatValue(row[header])),
                    );
                  }).toList(),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Text(
        'Generated by Advisor360 - Financial Planning Tool',
        style: pw.TextStyle(
          fontSize: 10,
          color: PdfColors.grey600,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static String _formatValue(dynamic value) {
    if (value == null) return 'N/A';
    
    if (value is double) {
      if (value >= 10000000) {
        return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
      } else if (value >= 100000) {
        return '₹${(value / 100000).toStringAsFixed(2)} L';
      } else {
        // Use Indian comma system (no K suffix)
        return IndianCurrencyUtils.formatCurrencyFull(value);
      }
    }
    
    if (value is int) {
      if (value >= 10000000) {
        return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
      } else if (value >= 100000) {
        return '₹${(value / 100000).toStringAsFixed(2)} L';
      } else {
        // Use Indian comma system (no K suffix)
        return IndianCurrencyUtils.formatCurrencyFull(value.toDouble());
      }
    }
    
    if (value is DateTime) {
      return DateFormat('dd/MM/yyyy').format(value);
    }
    
    return value.toString();
  }
}
