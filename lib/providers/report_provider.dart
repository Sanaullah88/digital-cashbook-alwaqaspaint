import 'package:digitalcashbook/core/services/report_service.dart';
import 'package:digitalcashbook/data/models/report_model.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:typed_data';

class ReportViewModel extends ChangeNotifier {
  final ReportService _reportService = ReportService();
  ReportResponse? _report;
  bool _isLoading = false;
  final Map<String, bool> _isGeneratingReport = {};
  String? _error;

  ReportResponse? get report => _report;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isGeneratingReportFor(String reportType) =>
      _isGeneratingReport[reportType] ?? false;

  Future<void> fetchReport({
    String? startDate,
    String? endDate,
    String? customerId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _report = await _reportService.fetchReportSummary(
        startDate: startDate,
        endDate: endDate,
        customerId: customerId,
      );
    } catch (e) {
      _error = e.toString();
      if (_error!.contains('Unauthorized') ||
          _error!.contains('No authentication token')) {
        _error = 'Please log in to view reports';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> generateReportPdf({
    String? startDate,
    String? endDate,
    String? customerId,
    required BuildContext context,
  }) async {
    _isGeneratingReport['pdf'] = true;
    _error = null;
    notifyListeners();

    try {
      // Generate the PDF report
      final pdfBytes = await _reportService.downloadReportPdf(
        startDate: startDate,
        endDate: endDate,
        customerId: customerId,
      );
      print('PDF Bytes Length: ${pdfBytes.length}');
      if (pdfBytes.isEmpty) {
        throw Exception('Empty PDF data received from API');
      }

      // Save to temporary directory
      final tempDir = await getTemporaryDirectory();
      await tempDir.create(recursive: true);
      final tempFilePath =
          '${tempDir.path}/Financial_Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final tempFile = File(tempFilePath);
      try {
        await tempFile.writeAsBytes(pdfBytes, flush: true);
        print(
            'Temporary PDF File Path: $tempFilePath, Exists: ${await tempFile.exists()}');
      } catch (e) {
        print('Failed to write temporary PDF: $e');
        throw Exception('Unable to write PDF to temporary storage: $e');
      }

      // Use file_picker for SAF
      try {
        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Save PDF Report',
          fileName:
              'Financial_Report_${DateTime.now().millisecondsSinceEpoch}.pdf',
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          bytes: pdfBytes, // Add this line
        );
        print('SAF PDF File Path: $filePath');

        if (filePath != null) {
          final saveFile = File(filePath);
          await saveFile.writeAsBytes(pdfBytes, flush: true);
          print('Saved PDF to: $filePath');
          return filePath;
        }
      } catch (e) {
        print('SAF PDF Error: $e');
        // Return temp file path if SAF fails
      }

      // Return temp file path if SAF fails or is canceled
      if (await tempFile.exists()) {
        return tempFilePath;
      } else {
        throw Exception('Temporary PDF file not found');
      }
    } catch (e) {
      _error = e.toString();
      print('Error generating PDF: $e');
      return '';
    } finally {
      _isGeneratingReport['pdf'] = false;
      notifyListeners();
    }
  }

  Future<String> generateReportExcel({
    String? startDate,
    String? endDate,
    String? customerId,
    required BuildContext context,
  }) async {
    _isGeneratingReport['excel'] = true;
    _error = null;
    notifyListeners();

    try {
      // Generate the Excel report
      final excelBytes = await _reportService.downloadReportExcel(
        startDate: startDate,
        endDate: endDate,
        customerId: customerId,
      );
      print('Excel Bytes Length: ${excelBytes.length}');
      if (excelBytes.isEmpty) {
        throw Exception('Empty Excel data received from API');
      }

      // Save to temporary directory
      final tempDir = await getTemporaryDirectory();
      await tempDir.create(recursive: true);
      final tempFilePath =
          '${tempDir.path}/Financial_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final tempFile = File(tempFilePath);
      try {
        await tempFile.writeAsBytes(excelBytes, flush: true);
        print(
            'Temporary Excel File Path: $tempFilePath, Exists: ${await tempFile.exists()}');
      } catch (e) {
        print('Failed to write temporary Excel: $e');
        throw Exception('Unable to write Excel to temporary storage: $e');
      }

      // Use file_picker for SAF
      try {
        final filePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Excel Report',
          fileName:
              'Financial_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx',
          type: FileType.custom,
          allowedExtensions: ['xlsx'],
          bytes: excelBytes, // Add this line
        );
        print('SAF Excel File Path: $filePath');

        if (filePath != null) {
          final saveFile = File(filePath);
          await saveFile.writeAsBytes(excelBytes, flush: true);
          print('Saved Excel to: $filePath');
          return filePath;
        }
      } catch (e) {
        print('SAF Excel Error: $e');
        // Return temp file path if SAF fails
      }

      // Return temp file path if SAF fails or is canceled
      if (await tempFile.exists()) {
        return tempFilePath;
      } else {
        throw Exception('Temporary Excel file not found');
      }
    } catch (e) {
      _error = e.toString();
      print('Error generating Excel: $e');
      return '';
    } finally {
      _isGeneratingReport['excel'] = false;
      notifyListeners();
    }
  }

  Map<String, String> getFinancialData() {
    if (_report == null) {
      return {
        'totalSales': '₨ 0.00',
        'totalExpenses': '₨ 0.00',
        'openingBalance': '₨ 0.00',
        'closingBalance': '₨ 0.00',
      };
    }

    return {
      'totalSales': '₨ ${_report!.totalReceipts.toStringAsFixed(2)}',
      'totalExpenses': '₨ ${_report!.totalPayments.toStringAsFixed(2)}',
      'openingBalance': '₨ ${_report!.openingBalance.toStringAsFixed(2)}',
      'closingBalance': '₨ ${_report!.balance.toStringAsFixed(2)}',
    };
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
