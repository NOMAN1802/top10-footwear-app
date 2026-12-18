/// Small helpers for Odoo 13 JSON values.
library;

/// many2one → id. Odoo sends `[id, "Name"]` or `false`.
int? m2oId(Object? v) => v is List && v.isNotEmpty ? v.first as int : null;

/// many2one → display name.
String? m2oName(Object? v) => v is List && v.length > 1 ? v[1] as String : null;

/// x2many → ids.
List<int> x2mIds(Object? v) => v is List ? v.cast<int>() : const [];

/// char fields come as `false` when empty.
String? str(Object? v) => v is String && v.isNotEmpty ? v : null;

double dbl(Object? v) => v is num ? v.toDouble() : 0;

/// Odoo datetimes are UTC text: `2026-12-07 04:02:00`.
DateTime? odooDate(Object? v) =>
    v is String ? DateTime.parse('${v.replaceFirst(' ', 'T')}Z').toLocal() : null;

String toOdooDate(DateTime d) {
  final u = d.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${u.year}-${two(u.month)}-${two(u.day)} '
      '${two(u.hour)}:${two(u.minute)}:${two(u.second)}';
}

/// `[start, end)` of a local day as an Odoo domain on [field].
List<dynamic> dayDomain(String field, DateTime day) {
  final from = DateTime(day.year, day.month, day.day);
  final to = from.add(const Duration(days: 1));
  return [
    [field, '>=', toOdooDate(from)],
    [field, '<', toOdooDate(to)],
  ];
}
