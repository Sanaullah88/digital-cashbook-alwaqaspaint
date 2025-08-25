import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';

class PDFViewerScreen extends StatelessWidget {
  final String filePath;
  final String customerName;

  const PDFViewerScreen({
    super.key,
    required this.filePath,
    required this.customerName,
  });

  @override
  Widget build(BuildContext context) {
    // Check if file exists before displaying
    final file = File(filePath);
    return FutureBuilder<bool>(
      future: file.exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data == true) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                customerName,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
            ),
            body: PDFView(
              filePath: filePath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
              onError: (error) {
                print('PDF View Error: $error');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error loading PDF: $error'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              onPageError: (page, error) {
                print('PDF Page Error on page $page: $error');
              },
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              customerName,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Failed to load PDF: File not found'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
