import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/money.dart';
import '../domain/invoice_models.dart';
import '../../../core/utils/text.dart';

/// Genera el PDF de la factura a partir de la copia fija guardada.
class InvoicePdfBuilder {
  /// Filas de la tabla de productos: encabezado y una fila por línea.
  static List<List<String>> tableRows(InvoiceRequest request) => [
    ['Producto', 'Cant.', 'Precio', 'Total'],
    for (final l in request.lines)
      [
        toPdfSafe(l.name),
        l.quantityLabel,
        l.priceLabel,
        formatCop(l.lineTotal),
      ],
  ];

  Future<Uint8List> build(InvoiceDocument doc) async {
    final r = doc.request;
    final res = doc.result;
    final date = DateFormat('dd/MM/yyyy HH:mm').format(r.issuedAt);
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
    final rows = tableRows(r);

    pw.Widget cell(String value, {bool right = false, pw.TextStyle? style}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 2),
          child: pw.Text(
            toPdfSafe(value),
            style: style,
            textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
          ),
        );

    pw.Widget totalRow(String label, int value, {bool strong = false}) =>
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: strong ? bold : null),
            pw.Text(formatCop(value), style: strong ? bold : null),
          ],
        );

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          if (res.isSimulated)
            pw.Container(
              width: double.infinity,
              color: PdfColors.orange,
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                'FACTURA SIMULADA - SIN VALIDEZ FISCAL',
                textAlign: pw.TextAlign.center,
                style: bold,
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Text(
            toPdfSafe(r.issuer.name),
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('NIT ${toPdfSafe(r.issuer.nit)}'),
          if (r.issuer.address.isNotEmpty) pw.Text(toPdfSafe(r.issuer.address)),
          if (r.issuer.phone.isNotEmpty)
            pw.Text('Tel. ${toPdfSafe(r.issuer.phone)}'),
          pw.Divider(),
          pw.Text('Factura N° ${res.number}', style: bold),
          pw.Text(date),
          pw.SizedBox(height: 6),
          pw.Text('Cliente: ${toPdfSafe(r.customer.name)}'),
          pw.Text(
            '${r.customer.documentType.label}: ${toPdfSafe(r.customer.document)}',
          ),
          pw.Text('Pago: ${r.paymentMethod.label}'),
          pw.SizedBox(height: 10),
          pw.Table(
            columnWidths: {
              0: const pw.FlexColumnWidth(5),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(3),
              3: const pw.FlexColumnWidth(3),
            },
            children: [
              for (var i = 0; i < rows.length; i++)
                pw.TableRow(
                  children: [
                    for (var c = 0; c < rows[i].length; c++)
                      cell(
                        rows[i][c],
                        right: c > 0,
                        style: i == 0 ? bold : null,
                      ),
                  ],
                ),
            ],
          ),
          pw.Divider(),
          totalRow('Subtotal', r.subtotal),
          totalRow('IVA', r.taxTotal),
          totalRow('Total', r.total, strong: true),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: res.qrData,
                width: 100,
                height: 100,
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('CUFE', style: bold),
                    pw.Text(res.cufe, style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }
}
