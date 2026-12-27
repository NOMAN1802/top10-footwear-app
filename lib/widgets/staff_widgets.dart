import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/theme.dart';
import '../models/staff.dart';
import '../models/user.dart';
import 'charts.dart';
import 'components.dart';

/// Square with a person's initials (or a day number).
class InitialsBox extends StatelessWidget {
  const InitialsBox(this.text, {super.key, this.size = 36});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.brandTint,
            borderRadius: BorderRadius.circular(AppSpace.rCard),
          ),
          child: Text(text,
              style: size > 40 ? AppText.title : AppText.bodyStrong.copyWith(fontSize: 13)),
        ),
      );
}

/// Grey strip above a list: what it holds, and what the right column is.
class ListStrip extends StatelessWidget {
  const ListStrip(this.left, {super.key, this.right});
  final String left;
  final String? right;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(children: [
          Expanded(child: Text(left, style: AppText.meta)),
          if (right != null) Text(right!, style: AppText.meta),
        ]),
      );
}

/// Person or outlet row: initials, name, one meta line, and what's on the
/// right ([badge] over [note]).
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.initials,
    required this.title,
    this.meta,
    this.badge,
    this.note,
    this.onTap,
  });
  final String initials;
  final String title;
  final String? meta;
  final Widget? badge;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
            child: Row(children: [
              InitialsBox(initials),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (meta != null)
                    Text(meta!, style: AppText.meta, maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              if (badge != null || note != null) ...[
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  ?badge,
                  if (badge != null && note != null) const SizedBox(height: 3),
                  if (note != null) Text(note!, style: AppText.meta),
                ]),
              ],
              if (onTap != null)
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(Icons.chevron_right, size: 16, color: AppColors.disabled),
                ),
            ]),
          ),
        ),
      );
}

String roleLabel(AppLocalizations t, Role r) => switch (r) {
      Role.cashier => t.roleCashier,
      Role.outletManager => t.roleOutletManager,
      Role.purchaseOfficer => t.rolePurchaseOfficer,
      Role.management => t.roleManagement,
      Role.admin => t.roleAdmin,
    };

String functionLabel(AppLocalizations t, AppFunction f) => switch (f) {
      AppFunction.sell => t.fnSell,
      AppFunction.exchangeReturn => t.fnExchange,
      AppFunction.refundOnly => t.fnRefund,
      AppFunction.closeDay => t.fnCloseDay,
      AppFunction.viewStock => t.fnViewStock,
      AppFunction.receiveGoods => t.fnReceive,
      AppFunction.purchase => t.fnPurchase,
      AppFunction.reports => t.fnReports,
      AppFunction.othersAttendance => t.fnOthersAttendance,
      AppFunction.employeeDetails => t.fnEmployeeDetails,
      AppFunction.userAccess => t.fnUserAccess,
    };

String dayStatusLabel(AppLocalizations t, AttendanceDay d) => switch (d.status) {
      DayStatus.present => t.stPresent,
      DayStatus.late => t.stLateMin(d.lateMinutes),
      DayStatus.absent => t.stAbsent,
      DayStatus.leave => t.stLeave,
      DayStatus.off => t.stOff,
      DayStatus.pending => t.stPending,
    };

class DayBadge extends StatelessWidget {
  const DayBadge(this.day, {super.key});
  final AttendanceDay day;

  @override
  Widget build(BuildContext context) => StatusBadge(
        dayStatusLabel(AppLocalizations.of(context), day),
        tone: switch (day.status) {
          DayStatus.present => BadgeTone.success,
          DayStatus.late => BadgeTone.warning,
          DayStatus.absent => BadgeTone.danger,
          DayStatus.leave => BadgeTone.info,
          DayStatus.off || DayStatus.pending => BadgeTone.neutral,
        },
      );
}

/// `6h 05m`
String hoursText(AppLocalizations t, Duration d) =>
    t.hoursMin(d.inHours, (d.inMinutes % 60).toString().padLeft(2, '0'));

/// `09:41 · 19:03 · 9h 22m`, or why there are no times.
String dayTimes(AppLocalizations t, AttendanceDay d) {
  if (d.checkIn == null) {
    return switch (d.status) {
      DayStatus.leave => d.leaveName ?? '',
      DayStatus.absent => t.noCheckIn,
      _ => '',
    };
  }
  final out = d.checkOut == null ? '—' : Fmt.time(d.checkOut!);
  return '${Fmt.time(d.checkIn!)} · $out'
      '${d.worked > Duration.zero ? ' · ${hoursText(t, d.worked)}' : ''}';
}

/// Present / late / absent / leave slices. [suffix] turns a count into the
/// legend figure (e.g. `5 days`).
List<DonutPart> attendanceParts(AppLocalizations t, AttendanceTotals x,
        {String Function(int)? suffix, bool onTime = false, bool withOff = false}) =>
    [
      for (final (label, s, c) in [
        (onTime ? t.stOnTime : t.stPresent, DayStatus.present, AppColors.attPresent),
        (t.stLate, DayStatus.late, AppColors.attLate),
        (t.stAbsent, DayStatus.absent, AppColors.attAbsent),
        (t.stLeave, DayStatus.leave, AppColors.attLeave),
      ])
        DonutPart(label, x.of(s).toDouble(), c, text: suffix?.call(x.of(s))),
      if (withOff && x.of(DayStatus.off) + x.of(DayStatus.pending) > 0)
        DonutPart(t.stOffOrPending,
            (x.of(DayStatus.off) + x.of(DayStatus.pending)).toDouble(), AppColors.line,
            text: suffix?.call(x.of(DayStatus.off) + x.of(DayStatus.pending))),
    ];
