import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

class PrintPreviewPage extends StatelessWidget {
  const PrintPreviewPage({super.key});

  // ================================
  // GENERATE PDF
  // ================================
  Future<pw.Document> _generatePdf() async {
    final pdf = pw.Document();

    // 🔥 Ambil data dari collection yang benar
    final snapshot = await FirebaseFirestore.instance
        .collection('tamu_kondangan')
        .orderBy('timestamp', descending: false)
        .get();

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              '💐 Daftar Tamu Kondangan 💐',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              'Laporan Kehadiran, Ucapan, dan Pilihan',
              style: pw.TextStyle(
                fontSize: 14,
                color: const PdfColor(0.5, 0.5, 0.5),
              ),
            ),
          ),
          pw.Divider(thickness: 1.2),
          pw.SizedBox(height: 15),

          // ============================
          // TABLE BARU — ADA SOUVENIR + PHOTOBOX
          // ============================
          pw.Table.fromTextArray(
            headers: [
              'Nama',
              'Email',
              'Hubungan',
              'Pesan',
              'Telepon',
              'Souvenir',
              'Photobox',
              'Waktu'
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.pink300,
            ),
            cellAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 9),
            border: pw.TableBorder.all(
              color: PdfColors.pink200,
              width: 0.8,
            ),

            // ============================
            // DATA ROW
            // ============================
            data: snapshot.docs.map((doc) {
              final d = doc.data();

              return [
                d['nama'] ?? '',
                d['email'] ?? '',
                d['hubungan'] ?? '',
                d['pesan'] ?? '',
                d['telepon'] ?? '',
                d['souvenir_name'] ?? '-',
                d['photobox_time'] ?? '-',
                (d['timestamp'] != null)
                    ? d['timestamp'].toDate().toString()
                    : ''
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Dicetak pada: ${DateTime.now()}',
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey600,
              ),
            ),
          ),
        ],
      ),
    );

    return pdf;
  }

  // ================================
  // UI
  // ================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F9),
      appBar: AppBar(
        elevation: 3,
        title: const Text(
          '🖨️ Cetak Daftar Tamu',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.pinkAccent.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.pink.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Colors.pinkAccent,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pratinjau PDF Laporan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lihat hasil sebelum mencetak laporan daftar tamu.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
              child: Container(
                color: Colors.white,
                child: PdfPreview(
                  build: (format) => _generatePdf().then((pdf) => pdf.save()),
                  pdfFileName: 'daftar_tamu_kondangan.pdf',
                  canChangeOrientation: false,
                  canChangePageFormat: false,
                  allowPrinting: true,
                  allowSharing: true,
                  initialPageFormat: PdfPageFormat.a4,
                  useActions: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
