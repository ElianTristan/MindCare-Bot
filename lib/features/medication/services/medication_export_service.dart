import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
// Firestore is accessed via FirestoreService; no direct import needed here

import '../../../core/services/firestore_service.dart';
import '../medication_model.dart';

class MedicationExportService {
  final _fire = FirestoreService();

  Future<Uint8List> _buildPdf(String uid, List<Medication> meds) async {
    final pdf = pw.Document();
    final now = DateTime.now();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('Pastillero Digital', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
          pw.Text('Fecha: ${now.day}/${now.month}/${now.year}'),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: ['Medicamento', 'Dosis', 'Frecuencia', 'Inicio', 'Fin', 'Activo', 'Horarios'],
            data: meds.map((m) => [
              m.name,
              m.dosage,
              m.frequencyLabel,
              _fmtDate(m.startDate),
              m.endDate != null ? _fmtDate(m.endDate!) : '-',
              m.isActive ? 'Sí' : 'No',
              m.times.map((t) => t.specificTime != null ? '${t.specificTime!.hour.toString().padLeft(2,'0')}:${t.specificTime!.minute.toString().padLeft(2,'0')}' : t.timeLabel).join(', '),
            ]).toList(),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  Future<void> exportUserMedications(String uid) async {
    // Traer todos los medicamentos
    final meds = await _fire.getAllMedicationsUnordered(uid);

    // Construir PDF
    final bytes = await _buildPdf(uid, meds);

    if (kIsWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'pastillero_${DateTime.now().millisecondsSinceEpoch}.pdf')
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      // Compartir directamente en iOS/Android desde memoria
      final xfile = XFile.fromData(
        bytes,
        name: 'pastillero_${DateTime.now().millisecondsSinceEpoch}.pdf',
        mimeType: 'application/pdf',
      );
      await Share.shareXFiles([
        xfile,
      ],
          subject: 'Pastillero Digital',
          text: 'Mi lista de medicamentos');
    }
  }
}
