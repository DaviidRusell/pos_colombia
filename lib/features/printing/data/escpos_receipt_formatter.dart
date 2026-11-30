import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money.dart';
import '../../../core/utils/text.dart';
import '../../invoicing/domain/invoice_models.dart';
import '../../settings/domain/printer_config.dart';
import '../domain/receipt_formatter.dart';

class EscPosReceiptFormatter implements ReceiptFormatter {
  Future<Generator> _generator(PaperWidth paper) async {
    final profile = await CapabilityProfile.load();
    return Generator(
      paper == PaperWidth.mm58 ? PaperSize.mm58 : PaperSize.mm80,
      profile,
    );
  }

  @override
  Future<List<int>> formatInvoice(InvoiceDocument doc, PaperWidth paper) async {
    final g = await _generator(paper);
    final r = doc.request;
    final res = doc.result;
    final bytes = <int>[...g.reset()];

    void text(String value, {PosStyles? styles}) => bytes.addAll(
      styles == null
          ? g.text(toPrintable(value))
          : g.text(toPrintable(value), styles: styles),
    );

    void pair(String left, String right, {bool bold = false}) => bytes.addAll(
      g.row([
        PosColumn(
          text: toPrintable(left),
          width: 6,
          styles: PosStyles(bold: bold),
        ),
        PosColumn(
          text: toPrintable(right),
          width: 6,
          styles: PosStyles(align: PosAlign.right, bold: bold),
        ),
      ]),
    );

    final centered = PosStyles(align: PosAlign.center);
    final centeredBold = PosStyles(align: PosAlign.center, bold: true);

    if (res.isSimulated) {
      text('FACTURA SIMULADA', styles: centeredBold);
      text('SIN VALIDEZ FISCAL', styles: centeredBold);
      bytes.addAll(g.hr());
    }
    text(r.issuer.name, styles: centeredBold);
    text('NIT ${r.issuer.nit}', styles: centered);
    if (r.issuer.address.isNotEmpty) text(r.issuer.address, styles: centered);
    if (r.issuer.phone.isNotEmpty) {
      text('Tel. ${r.issuer.phone}', styles: centered);
    }
    bytes.addAll(g.hr());

    text('Factura N. ${res.number}', styles: PosStyles(bold: true));
    text(DateFormat('dd/MM/yyyy HH:mm').format(r.issuedAt));
    text('Cliente: ${r.customer.name}');
    text('${r.customer.documentType.label}: ${r.customer.document}');
    bytes.addAll(g.hr());

    for (final line in r.lines) {
      text(line.name);
      if (line.unit.isWeight) {
        text('${line.quantityLabel} x ${line.priceLabel}');
        pair('', formatCop(line.lineTotal));
      } else {
        pair(
          '${line.quantity} x ${formatCop(line.unitPrice)}',
          formatCop(line.lineTotal),
        );
      }
    }
    bytes.addAll(g.hr());

    pair('Subtotal', formatCop(r.subtotal));
    pair('IVA', formatCop(r.taxTotal));
    pair('TOTAL', formatCop(r.total), bold: true);
    text('Pago: ${r.paymentMethod.label}');
    bytes.addAll(g.hr());

    bytes.addAll(g.qrcode(res.qrData));
    text('CUFE', styles: centeredBold);
    bytes.addAll(
      g.text(res.cufe, styles: PosStyles(fontType: PosFontType.fontB)),
    );
    if (res.emailSentTo != null) text('Enviada a ${res.emailSentTo}');
    bytes.addAll(g.feed(3));
    return bytes;
  }

  @override
  Future<List<int>> formatTest(PaperWidth paper) async {
    final g = await _generator(paper);
    return [
      ...g.reset(),
      ...g.text(
        'PRUEBA DE IMPRESION',
        styles: PosStyles(align: PosAlign.center, bold: true),
      ),
      ...g.text(
        'Impresora conectada',
        styles: PosStyles(align: PosAlign.center),
      ),
      ...g.text(
        'Papel: ${paper.label}',
        styles: PosStyles(align: PosAlign.center),
      ),
      ...g.qrcode('POS Colombia'),
      ...g.feed(3),
    ];
  }
}
