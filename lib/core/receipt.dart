import '../models/catalog.dart';
import '../models/pos.dart';
import 'format.dart';

/// One line of the receipt. The same lines feed the on-screen preview and
/// the printed PDF, so what the cashier sees is what prints.
class ReceiptLine {
  const ReceiptLine(this.left, {this.right = '', this.bold = false, this.center = false})
      : rule = false;
  const ReceiptLine.rule()
      : left = '',
        right = '',
        bold = false,
        center = false,
        rule = true;
  final String left;
  final String right;
  final bool bold;
  final bool center;
  final bool rule;
}

/// Shop details printed on every receipt. Placeholders until the client
/// supplies them (PRD.md §7, UISpec.md §7).
class ReceiptHeader {
  const ReceiptHeader({
    this.brand = '[BRAND NAME]',
    this.address = '[OUTLET ADDRESS]',
    this.phone = '[PHONE]',
    this.bin = 'BIN [VAT REG NO]',
    this.policy = '[EXCHANGE POLICY — e.g. size exchange within 7 days with '
        'this bill; unworn pairs only]',
  });
  final String brand;
  final String address;
  final String phone;
  final String bin;
  final String policy;
}

/// Builds receipt lines from an order (Receipt.dc.html).
List<ReceiptLine> buildReceipt(
  PosOrder order, {
  required String outletName,
  required Map<int, Variant> variants,
  required Map<int, Style> styles,
  required Map<int, PaymentMethod> methods,
  ReceiptHeader header = const ReceiptHeader(),
}) {
  final l = <ReceiptLine>[
    ReceiptLine(header.brand, bold: true, center: true),
    ReceiptLine(outletName, center: true),
    ReceiptLine('${header.address} · ${header.phone}', center: true),
    ReceiptLine(header.bin, center: true),
    const ReceiptLine.rule(),
    ReceiptLine('Bill ${order.name}', right: Fmt.shortDate(order.dateOrder)),
    ReceiptLine('Cashier: ${order.cashierName ?? '-'}', right: Fmt.time(order.dateOrder)),
    if (order.partnerPhone != null) ReceiptLine('Customer', right: order.partnerPhone!),
    if (order.refundOfUid != null) ReceiptLine('Against bill', right: order.refundOfUid!),
    const ReceiptLine.rule(),
  ];
  for (final line in order.lines) {
    final v = variants[line.variantId];
    final s = v == null ? null : styles[v.styleId];
    final what = s == null
        ? 'Item ${line.variantId}'
        : (s.sizes.length == 1 ? '${s.name} · ${v!.color}' : '${s.name} · ${v!.color} · ${v.size}');
    l
      ..add(ReceiptLine(line.qty < 0 ? 'RETURN $what' : what))
      ..add(ReceiptLine('  ${s?.code ?? ''}  ${line.qty} × ${Fmt.plain(line.priceUnit)}',
          right: Fmt.plain(line.subtotalIncl)));
  }
  final pairs = order.lines.fold<int>(0, (a, x) => a + x.qty.abs());
  l
    ..add(const ReceiptLine.rule())
    ..add(ReceiptLine('TOTAL · $pairs ${pairs == 1 ? 'pair' : 'pairs'}',
        right: Fmt.money(order.amountTotal), bold: true))
    ..add(ReceiptLine('incl. VAT 7.5%', right: Fmt.plain(Vat.includedIn(order.amountTotal))))
    ..add(const ReceiptLine.rule());
  for (final p in order.payments) {
    final name = methods[p.methodId]?.name ?? '';
    l.add(ReceiptLine(p.trxId == null || p.trxId!.isEmpty ? name : '$name ${p.trxId}',
        right: Fmt.plain(p.amount)));
  }
  if (order.amountReturn > 0.004) {
    l.add(ReceiptLine('Change', right: Fmt.plain(order.amountReturn), bold: true));
  }
  return l
    ..add(const ReceiptLine.rule())
    ..add(ReceiptLine(header.policy, center: true));
}

/// Plain-text receipt, for SMS and tests.
String receiptText(List<ReceiptLine> lines, {int width = 42}) {
  final b = StringBuffer();
  for (final l in lines) {
    if (l.rule) {
      b.writeln('-' * width);
    } else if (l.right.isEmpty) {
      b.writeln(l.left);
    } else {
      final pad = width - l.left.length - l.right.length;
      b.writeln('${l.left}${' ' * (pad < 1 ? 1 : pad)}${l.right}');
    }
  }
  return b.toString();
}
