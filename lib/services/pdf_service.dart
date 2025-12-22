import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../data/models.dart';

class PdfService {
  // Build the PDF document contents (shared by bytes/file outputs)
  static pw.Document _buildDocument(Client client, List<Goal> goals, List<Touchpoint> touchpoints, List<UsedTool> goalIdentificationTools) {
    final pdf = pw.Document();
    // Load a unicode-capable font from Google Fonts subset hosted by the package
    final baseFont = pw.Font.helvetica();
    final boldFont = pw.Font.helveticaBold();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(client, baseFont, boldFont),
          pw.SizedBox(height: 20),
          _buildPersonalInfo(client, baseFont, boldFont),
          pw.SizedBox(height: 20),
          _buildFinancialInfo(client, baseFont, boldFont),
          pw.SizedBox(height: 20),
          _buildGoalsSection(goals, baseFont, boldFont),
          pw.SizedBox(height: 20),
          _buildTouchpointsSection(touchpoints, baseFont, boldFont),
          pw.SizedBox(height: 20),
          _buildToolsSection(goalIdentificationTools, baseFont, boldFont),
        ],
      ),
    );
    return pdf;
  }

  // Get bytes (works across platforms; ideal for web download/share)
  static Future<Uint8List> generateClientReportBytes(Client client, List<Goal> goals, List<Touchpoint> touchpoints, List<UsedTool> goalIdentificationTools) async {
    final pdf = _buildDocument(client, goals, touchpoints, goalIdentificationTools);
    return await pdf.save();
  }

  // Save to a temporary file (mobile/desktop convenience)
  static Future<File> generateClientReport(Client client, List<Goal> goals, List<Touchpoint> touchpoints, List<UsedTool> goalIdentificationTools) async {
    final bytes = await generateClientReportBytes(client, goals, touchpoints, goalIdentificationTools);
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/client_report_${client.id}.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  static pw.Widget _buildHeader(Client client, pw.Font base, pw.Font bold) {
    return pw.Column(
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
                    font: bold,
                    fontSize: 24,
                    color: PdfColors.blue,
                  ),
                ),
                pw.Text(
                  'Financial Advisory CRM',
                  style: pw.TextStyle(
                    font: base,
                    fontSize: 12,
                    color: PdfColors.grey,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Client Report',
                  style: pw.TextStyle(
                    font: bold,
                    fontSize: 18,
                  ),
                ),
                pw.Text(
                  DateFormat('dd/MM/yyyy').format(DateTime.now()),
                  style: pw.TextStyle(
                    font: base,
                    fontSize: 12,
                    color: PdfColors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.Divider(thickness: 2),
        pw.SizedBox(height: 16),
        pw.Text(
          client.name,
          style: pw.TextStyle(
            font: bold,
            fontSize: 28,
          ),
        ),
        pw.Text(
          'Client ID: ${client.id}',
          style: pw.TextStyle(
            font: base,
            fontSize: 12,
            color: PdfColors.grey,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPersonalInfo(Client client, pw.Font base, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Personal Information',
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 12),
          _buildInfoRow('Age', client.age.toString(), base),
          _buildInfoRow('Date of Birth', client.dateOfBirth != null
              ? DateFormat('dd/MM/yyyy').format(client.dateOfBirth!)
              : 'N/A', base),
          _buildInfoRow('Phone', client.phone ?? 'N/A', base),
          _buildInfoRow('Email', client.email ?? 'N/A', base),
          _buildInfoRow('Address', client.address ?? 'N/A', base),
          _buildInfoRow('Aadhaar Number', client.aadhaarNumber ?? 'N/A', base),
          _buildInfoRow('PAN Number', client.panNumber ?? 'N/A', base),
        ],
      ),
    );
  }

  static pw.Widget _buildFinancialInfo(Client client, pw.Font base, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Financial Information',
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 12),
          _buildInfoRow('Risk Profile', client.riskProfile, base),
          _buildInfoRow('AUM', client.aum != null
              ? '₹${NumberFormat('#,##,###').format(client.aum)}'
              : 'N/A', base),
          _buildInfoRow('SIP Amount', client.sipAmount != null
              ? '₹${NumberFormat('#,##,###').format(client.sipAmount)}/month'
              : 'N/A', base),
          _buildInfoRow('Newsletter Subscription', client.newsletterOptIn == true ? 'Yes' : 'No', base),
        ],
      ),
    );
  }

  static pw.Widget _buildGoalsSection(List<Goal> goals, pw.Font base, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Financial Goals',
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 12),
          if (goals.isEmpty)
            pw.Text('No goals defined yet.', style: pw.TextStyle(font: base))
          else
            ...goals.map((goal) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    goal.name,
                    style: pw.TextStyle(font: bold),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Type: ${goal.type.name.toUpperCase()}', style: pw.TextStyle(font: base)),
                  pw.Text('Target Date: ${DateFormat('dd/MM/yyyy').format(goal.targetDate)}', style: pw.TextStyle(font: base)),
                  pw.Text('Target Amount: ₹${NumberFormat('#,##,###').format(goal.targetAmount)}', style: pw.TextStyle(font: base)),
                  if (goal.currentAmount != null)
                    pw.Text('Current Amount: ₹${NumberFormat('#,##,###').format(goal.currentAmount)}', style: pw.TextStyle(font: base)),
                  if (goal.notes != null && goal.notes!.isNotEmpty)
                    pw.Text('Notes: ${goal.notes}', style: pw.TextStyle(font: base)),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildTouchpointsSection(List<Touchpoint> touchpoints, pw.Font base, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Touchpoints',
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 12),
          if (touchpoints.isEmpty)
            pw.Text('No touchpoints recorded yet.', style: pw.TextStyle(font: base))
          else
            ...touchpoints.map((touchpoint) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    touchpoint.title,
                    style: pw.TextStyle(font: bold),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Type: ${touchpoint.type}', style: pw.TextStyle(font: base)),
                  pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(touchpoint.date)}', style: pw.TextStyle(font: base)),
                  pw.Text('Status: ${(touchpoint.status ?? TouchpointStatus.scheduled).name.toUpperCase()}', style: pw.TextStyle(font: base)),
                  if (touchpoint.notes != null && touchpoint.notes!.isNotEmpty)
                    pw.Text('Notes: ${touchpoint.notes}', style: pw.TextStyle(font: base)),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildToolsSection(List<UsedTool> goalIdentificationTools, pw.Font base, pw.Font bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Goal Identification Tools Used',
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 12),
          if (goalIdentificationTools.isEmpty)
            pw.Text('No goal identification tools used yet.', style: pw.TextStyle(font: base))
          else
            ...goalIdentificationTools.map((tool) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _getToolDisplayName(tool.type),
                    style: pw.TextStyle(font: bold),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Date Used: ${DateFormat('dd/MM/yyyy').format(tool.date)}', style: pw.TextStyle(font: base)),
                  if (tool.notes != null && tool.notes!.isNotEmpty)
                    pw.Text('Notes: ${tool.notes}', style: pw.TextStyle(font: base)),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value, pw.Font base) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: base,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                font: base,
                fontWeight: pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _getToolDisplayName(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return 'Risk Assessment Tool';
      case ToolType.hlv:
        return 'Human Life Value (HLV) Calculator';
      case ToolType.surplus:
        return 'Surplus Calculator';
      case ToolType.cashSurplus:
        return 'Cash Surplus Calculator';
      case ToolType.childEducation:
        return 'Child Education Calculator';
      case ToolType.insurance:
        return 'Insurance Calculator (HLV & MediClaim)';
      case ToolType.retirement:
        return 'Retirement Calculator';
      case ToolType.other:
        return 'Other Tool';
    }
  }
} 