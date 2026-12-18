import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/core/format.dart';

void main() {
  test('money uses taka sign, grouping and 2 decimals', () {
    expect(Fmt.money(1234), '৳ 1,234.00');
    expect(Fmt.money(-350.5), '৳ -350.50');
  });

  test('short axis labels', () {
    expect(Fmt.short(250000), '250k');
    expect(Fmt.short(1200000), '1.2M');
    expect(Fmt.short(900), '900');
  });

  test('VAT included in a 7.5% price-inclusive amount', () {
    // 3,450 incl. VAT -> 240.70 VAT
    expect(Vat.includedIn(3450), 240.70);
    expect(Vat.addedTo(1000, 0.15), 150.0);
  });
}
