import 'dart:typed_data';

import 'package:excel/excel.dart' as xls;
import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generic export/print utility for report tables. Used across every report
/// screen (Sale/Purchase Register, Stock Report, Ledger Reports, etc.) so
/// export logic lives in one place instead of being reimplemented per page.
class ExportService {
  const ExportService._();

  /// Opens the platform print/preview dialog for a simple tabular report.
  /// Covers both the "PDF export" and "print preview" requirements: the
  /// dialog itself lets the user print, save as PDF, or share.
  static Future<void> printOrExportPdf({
    required String title,
    required List<String> columns,
    required List<List<String>> rows,
    String? subtitle,
  }) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => [
          pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          if (subtitle != null) pw.Text(subtitle, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: columns,
            data: rows,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerLeft,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => document.save(),
      name: '$title.pdf',
    );
  }

  /// Builds an .xlsx workbook from the given rows and saves/downloads it.
  static Future<void> exportToExcel({
    required String title,
    required List<String> columns,
    required List<List<String>> rows,
  }) async {
    final workbook = xls.Excel.createExcel();
    final sheetName = workbook.getDefaultSheet() ?? 'Sheet1';
    final sheet = workbook[sheetName];

    sheet.appendRow(columns.map((c) => xls.TextCellValue(c)).toList());
    for (final row in rows) {
      sheet.appendRow(row.map((c) => xls.TextCellValue(c)).toList());
    }

    final bytes = workbook.save();
    if (bytes == null) {
      throw Exception('Failed to generate Excel file.');
    }

    await FileSaver.instance.saveFile(
      name: title,
      bytes: Uint8List.fromList(bytes),
      ext: 'xlsx',
      mimeType: MimeType.microsoftExcel,
    );
  }
}
