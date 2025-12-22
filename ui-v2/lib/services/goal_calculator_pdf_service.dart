import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:math' as math;
import '../shared/indian_currency_utils.dart';

/// Enhanced PDF download service for Goal Identification Calculators
class GoalCalculatorPdfService {
  /// Download PDF for any goal calculator with comprehensive data
  static Future<void> downloadGoalCalculatorPDF({
    required String calculatorType,
    required String clientName,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    List<Map<String, dynamic>>? additionalData,
    String? description,
    String? recommendations,
    Map<String, dynamic>? insights,
    Map<String, dynamic>? summaryStats,
    List<String>? keyTakeaways,
  }) async {
    try {
      final pdfBytes = await _generateGoalCalculatorPDF(
        calculatorType: calculatorType,
        clientName: clientName,
        inputs: inputs,
        results: results,
        additionalData: additionalData,
        description: description,
        recommendations: recommendations,
        insights: insights,
        summaryStats: summaryStats,
        keyTakeaways: keyTakeaways,
      );

      // Use printing package to share/download PDF
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '${calculatorType.replaceAll(' ', '_')}_${clientName.replaceAll(' ', '_')}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
      );
    } catch (e) {
      debugPrint('PDF download error: $e');
      rethrow;
    }
  }

  /// Get Unicode-supporting font (loads Roboto or falls back to Helvetica)
  static Future<pw.Font> _getUnicodeFont() async {
    try {
      // Try to load Roboto font which supports Unicode including rupee symbol
      try {
        final fontData = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
        final ttf = pw.Font.ttf(fontData);
        debugPrint('Successfully loaded Roboto font for Unicode support');
        return ttf;
      } catch (e) {
        debugPrint('Could not load Roboto font: $e');
        // Try alternative font paths
        try {
          final fontData = await rootBundle.load("assets/fonts/NotoSans-Regular.ttf");
          final ttf = pw.Font.ttf(fontData);
          debugPrint('Successfully loaded Noto Sans font for Unicode support');
          return ttf;
        } catch (e2) {
          debugPrint('Could not load Noto Sans font: $e2');
        }
      }
      
      // Fallback - but avoid Helvetica Bold
      debugPrint('Warning: No Unicode font found. Using Helvetica (may have Unicode limitations)');
      return pw.Font.helvetica();
    } catch (e) {
      debugPrint('Error loading Unicode font: $e');
      return pw.Font.helvetica();
    }
  }

  /// Get Unicode-supporting bold font (loads Roboto Bold or uses Regular with bold weight)
  static Future<pw.Font> _getUnicodeBoldFont() async {
    try {
      // Try to load Roboto Bold font
      try {
        final fontData = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");
        final ttf = pw.Font.ttf(fontData);
        debugPrint('Successfully loaded Roboto Bold font for Unicode support');
        return ttf;
      } catch (e) {
        debugPrint('Could not load Roboto Bold font: $e');
        // Fallback to Regular font - bold weight will be applied via TextStyle
        return await _getUnicodeFont();
      }
    } catch (e) {
      debugPrint('Error loading Unicode bold font: $e');
      return await _getUnicodeFont();
    }
  }

  /// Generate comprehensive PDF bytes for goal calculator
  static Future<Uint8List> _generateGoalCalculatorPDF({
    required String calculatorType,
    required String clientName,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    List<Map<String, dynamic>>? additionalData,
    String? description,
    String? recommendations,
    Map<String, dynamic>? insights,
    Map<String, dynamic>? summaryStats,
    List<String>? keyTakeaways,
  }) async {
    final pdf = pw.Document();
    final unicodeFont = await _getUnicodeFont();
    final unicodeBoldFont = await _getUnicodeBoldFont();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: pw.ThemeData.withFont(
          base: unicodeFont,
          bold: unicodeBoldFont,
        ),
        build: (pw.Context context) {
          return [
            // Header with branding
            _buildHeader(calculatorType, clientName),
            pw.SizedBox(height: 20),
            
            // Executive Summary - keep heading and content together
            _buildExecutiveSummary(results, summaryStats),
            pw.SizedBox(height: 20),
            
            // Description section - keep heading and content together
            if (description != null && description.isNotEmpty) ...[
              _buildDescriptionSection(description),
              pw.SizedBox(height: 16),
            ],
            
            // Key Takeaways - keep heading and content together
            if (keyTakeaways != null && keyTakeaways.isNotEmpty) ...[
              _buildKeyTakeaways(keyTakeaways),
              pw.SizedBox(height: 16),
            ],
            
            // Input Parameters Section - keep heading and content together
            _buildInputsSection(inputs),
            pw.SizedBox(height: 16),
            
            // Results Section with highlights - keep heading and content together
            _buildResultsSection(results),
            
            // Insights Section - keep heading and content together
            if (insights != null && insights.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              _buildInsightsSection(insights),
            ],
            
            // Summary Statistics - keep heading and content together
            if (summaryStats != null && summaryStats.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              _buildSummaryStatsSection(summaryStats),
            ],
            
            // Additional Data Table (if any) - keep heading and content together
            if (additionalData != null && additionalData.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              _buildAdditionalDataSection(additionalData),
            ],
            
            // Recommendations Section - keep heading and content together
            if (recommendations != null && recommendations.isNotEmpty) ...[
              pw.SizedBox(height: 16),
              _buildRecommendationsSection(recommendations),
            ],
            
            // Action Items - keep heading and content together
            _buildActionItemsSection(results, calculatorType),
            
            // Footer
            pw.Spacer(),
            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Build professional header with branding
  static pw.Widget _buildHeader(String calculatorType, String clientName) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [PdfColors.blue900, PdfColors.blue700],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ADVISOR-360',
                    style: pw.TextStyle(
                      fontSize: 26,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Comprehensive Financial Planning Report',
                    style: pw.TextStyle(
                      fontSize: 13,
                      color: PdfColors.grey200,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    DateFormat('dd MMM yyyy').format(DateTime.now()),
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey200,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    DateFormat('HH:mm').format(DateTime.now()),
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey300,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.Divider(color: PdfColors.white, thickness: 1),
          pw.SizedBox(height: 12),
          pw.Text(
            calculatorType,
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Client: $clientName',
            style: pw.TextStyle(
              fontSize: 14,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Build executive summary
  static pw.Widget _buildExecutiveSummary(Map<String, dynamic> results, Map<String, dynamic>? summaryStats) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        border: pw.Border.all(color: PdfColors.blue300, width: 2),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Executive Summary',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'This report provides a comprehensive analysis of your financial planning requirements. The calculations are based on current market conditions and standard financial planning principles. Review all sections carefully and consult with your financial advisor before making investment decisions.',
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey800,
              height: 1.5,
            ),
          ),
          if (summaryStats != null && summaryStats.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Row(
              children: [
                for (var entry in summaryStats.entries.take(3))
                  pw.Expanded(
                    child: pw.Container(
                      margin: const pw.EdgeInsets.only(right: 8),
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        border: pw.Border.all(color: PdfColors.blue200),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            _formatParameterName(entry.key),
                            style: pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.grey600,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            _formatValue(entry.value),
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Build key takeaways section
  static pw.Widget _buildKeyTakeaways(List<String> takeaways) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.green50,
        border: pw.Border.all(color: PdfColors.green300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Key Takeaways',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 10),
          ...takeaways.map((takeaway) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    margin: const pw.EdgeInsets.only(top: 4, right: 8),
                    width: 6,
                    height: 6,
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.green700,
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      takeaway,
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey800,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Build description section
  static pw.Widget _buildDescriptionSection(String description) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey50,
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Overview',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            description,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Build inputs section with comprehensive table
  static pw.Widget _buildInputsSection(Map<String, dynamic> inputs) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.blue700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Input Parameters',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300, width: 1),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.grey300,
              width: 0.5,
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.2),
              1: const pw.FlexColumnWidth(2.8),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.blue100,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Text(
                      'Parameter',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                        color: PdfColors.blue900,
                      ),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Text(
                      'Value',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                        color: PdfColors.blue900,
                      ),
                    ),
                  ),
                ],
              ),
              // Data rows
              ...inputs.entries.map((entry) {
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: inputs.entries.toList().indexOf(entry) % 2 == 0
                        ? PdfColors.white
                        : PdfColors.grey50,
                  ),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        _formatParameterName(entry.key),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        _formatValue(entry.value),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  /// Build results section with highlights
  static pw.Widget _buildResultsSection(Map<String, dynamic> results) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.green700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Calculated Results',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.green700, width: 1.5),
            borderRadius: pw.BorderRadius.circular(6),
            color: PdfColors.green50,
          ),
          child: pw.Table(
            border: pw.TableBorder.all(
              color: PdfColors.green300,
              width: 0.5,
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.2),
              1: const pw.FlexColumnWidth(2.8),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.green100,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Text(
                      'Result',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                        color: PdfColors.green900,
                      ),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Text(
                      'Value',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11,
                        color: PdfColors.green900,
                      ),
                    ),
                  ),
                ],
              ),
              // Data rows
              ...results.entries.map((entry) {
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: results.entries.toList().indexOf(entry) % 2 == 0
                        ? PdfColors.green50
                        : PdfColors.white,
                  ),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        _formatParameterName(entry.key),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.normal,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Text(
                        _formatValue(entry.value),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  /// Build insights section
  static pw.Widget _buildInsightsSection(Map<String, dynamic> insights) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.purple700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Financial Insights',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: PdfColors.purple50,
            border: pw.Border.all(color: PdfColors.purple300),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              ...insights.entries.map((entry) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 10),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        _formatParameterName(entry.key),
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.purple900,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        _formatValue(entry.value),
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey800,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  /// Build summary statistics section
  static pw.Widget _buildSummaryStatsSection(Map<String, dynamic> stats) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.orange700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Summary Statistics',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Wrap(
          spacing: 8,
          runSpacing: 8,
          children: stats.entries.map((entry) {
            return pw.Container(
              width: 150,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.orange50,
                border: pw.Border.all(color: PdfColors.orange300),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _formatParameterName(entry.key),
                    style: pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey600,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    _formatValue(entry.value),
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.orange900,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Build additional data section (for tables like monthly breakdown)
  static pw.Widget _buildAdditionalDataSection(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return pw.SizedBox.shrink();

    final headers = data.first.keys.toList();
    final maxRows = math.min(data.length, 24); // Limit to 24 rows per page
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.indigo700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Detailed Analysis',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: Map.fromIterable(
              List.generate(headers.length, (i) => i),
              key: (i) => i,
              value: (i) => const pw.FlexColumnWidth(1),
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
                      _formatParameterName(header),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 9,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  );
                }).toList(),
              ),
              // Data rows
              ...data.take(maxRows).map((row) {
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: data.indexOf(row) % 2 == 0
                        ? PdfColors.white
                        : PdfColors.grey50,
                  ),
                  children: headers.map((header) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(7),
                      child: pw.Text(
                        _formatValue(row[header]),
                        style: pw.TextStyle(
                          fontSize: 8,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
            ],
          ),
        ),
        if (data.length > maxRows)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              'Note: Showing first $maxRows rows. Total rows: ${data.length}',
              style: pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey600,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  /// Build recommendations section
  static pw.Widget _buildRecommendationsSection(String recommendations) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.amber700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Recommendations',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: PdfColors.amber50,
            border: pw.Border.all(color: PdfColors.amber300),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            recommendations,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey800,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  /// Build action items section
  static pw.Widget _buildActionItemsSection(Map<String, dynamic> results, String calculatorType) {
    final actionItems = <String>[];
    
    // Generate action items based on calculator type and results
    if (calculatorType.toLowerCase().contains('retirement')) {
      actionItems.addAll([
        'Start investing the recommended monthly SIP amount immediately',
        'Set up automatic SIP transfers to ensure consistency',
        'Review and adjust your investment portfolio annually',
        'Consider increasing SIP by 5-10% annually to account for salary growth',
        'Monitor your retirement corpus progress every 6 months',
      ]);
    } else if (calculatorType.toLowerCase().contains('education')) {
      actionItems.addAll([
        'Begin investing in the recommended SIP amounts for each education goal',
        'Consider education-specific investment products like Sukanya Samriddhi Yojana',
        'Review education costs annually and adjust investments accordingly',
        'Start early to benefit from compounding returns',
      ]);
    } else if (calculatorType.toLowerCase().contains('swp')) {
      actionItems.addAll([
        'Ensure your corpus is invested in appropriate instruments',
        'Monitor withdrawal rates and adjust if needed',
        'Review your SWP plan annually',
        'Consider tax implications of withdrawals',
      ]);
    } else if (calculatorType.toLowerCase().contains('insurance')) {
      actionItems.addAll([
        'Review your existing insurance policies',
        'Purchase additional coverage if shortfall exists',
        'Consider term insurance for life cover',
        'Review health insurance coverage annually',
      ]);
    } else if (calculatorType.toLowerCase().contains('cash surplus')) {
      actionItems.addAll([
        'Invest surplus funds in appropriate instruments',
        'Build emergency fund equivalent to 6 months expenses',
        'Review expenses and identify areas for optimization',
        'Consider tax-saving investments',
      ]);
    }

    if (actionItems.isEmpty) return pw.SizedBox.shrink();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 16),
        pw.Row(
          children: [
            pw.Container(
              width: 4,
              height: 20,
              decoration: const pw.BoxDecoration(
                color: PdfColors.teal700,
                borderRadius: pw.BorderRadius.horizontal(left: pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Text(
              'Action Items',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: PdfColors.teal50,
            border: pw.Border.all(color: PdfColors.teal300),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: actionItems.map((item) {
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      margin: const pw.EdgeInsets.only(top: 4, right: 8),
                      width: 6,
                      height: 6,
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.teal700,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        item,
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey800,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Build footer with branding
  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey300, width: 1),
        ),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            'Generated by Advisor360 - Financial Planning Tool',
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey600,
              fontStyle: pw.FontStyle.italic,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Confidential Report - For Internal Use Only | This report is for informational purposes only and should not be considered as financial advice.',
            style: pw.TextStyle(
              fontSize: 8,
              color: PdfColors.grey500,
            ),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Format parameter names for better readability
  static String _formatParameterName(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty 
            ? '' 
            : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ')
        .trim();
  }

  /// Format values for display (with rupee symbol support)
  static String _formatValue(dynamic value) {
    if (value == null) return 'N/A';
    
    if (value is double) {
      return _formatCurrency(value);
    }
    
    if (value is int) {
      if (value >= 1000) {
        return _formatCurrency(value.toDouble());
      }
      return value.toString();
    }
    
    if (value is DateTime) {
      return DateFormat('dd/MM/yyyy').format(value);
    }
    
    if (value is String) {
      // Check if string represents a number (may already have ₹ symbol)
      String cleaned = value.replaceAll('INR ', '₹').replaceAll('Rs.', '₹').replaceAll('Rs ', '₹');
      final numValue = num.tryParse(cleaned.replaceAll(RegExp(r'[^\d.]'), ''));
      if (numValue != null && numValue >= 1000) {
        return _formatCurrency(numValue.toDouble());
      }
      return cleaned;
    }
    
    return value.toString();
  }

  /// Format currency values in Indian format (with rupee symbol)
  static String _formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(value);
    }
  }
}
