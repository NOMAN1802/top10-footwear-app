import 'package:material_ui/material_ui.dart';

/// Colour tokens from UISpec.md §2. No other colours may be used.
abstract final class AppColors {
  static const ink = Color(0xFF14213D);
  static const ink2 = Color(0xFF3B4651);
  static const muted = Color(0xFF5B6470);
  static const disabled = Color(0xFF9AA3AD);
  static const line = Color(0xFFE2E5E9);
  static const lineSoft = Color(0xFFF0F2F4);
  static const field = Color(0xFFCBD2D9);
  static const bg = Color(0xFFF3F4F6);
  static const surface = Color(0xFFFFFFFF);
  // Primary = dark navy, same as `ink` (client, 8 Dec 2026); no red anywhere.
  static const brand = Color(0xFF14213D);
  static const brandTint = Color(0xFFEDF0F5);
  static const brandDark = Color(0xFF14213D);
  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFB45309);
  /// Out of stock, returns, errors: dark grey + a word or icon (no red).
  static const danger = Color(0xFF3B4651);
  static const infoTint = Color(0xFFEEF4FB);
  static const info = Color(0xFF1E4E8C);

  // Stock grid cell tints (UISpec.md §5).
  static const dangerTint = Color(0xFFE9ECEF);
  static const warningTint = Color(0xFFFFF7E6);

  // Chart slots (UISpec.md §2 / §6).
  static const chart1 = Color(0xFF257DE0); // Sales, Cash
  static const chart2 = Color(0xFFF47230); // Purchases, bKash
  static const chart3 = Color(0xFF00B894); // Card
  static const chart4 = Color(0xFFF2A600); // Nagad
  static const chart5 = Color(0xFFEE7FAC); // fifth category, donuts only
  static const chartSlots = [chart1, chart2, chart3, chart4, chart5];
  static const chart1Stripe = Color(0xFFA9CBF2);
  static const chartGrid = Color(0xFFEDEFF2);

  // Attendance donut and calendar (UISpec.md §6).
  static const attPresent = Color(0xFF0AAC23);
  static const attLate = Color(0xFFFBB315);
  static const attAbsent = Color(0xFF8A94A0);
  static const attLeave = Color(0xFF257DE0);
  static const successTint = Color(0xFFEAF6EE);
}

/// Spacing and shape from UISpec.md §4 (4 px grid).
abstract final class AppSpace {
  static const screen = 16.0;
  static const aroundCard = 12.0;
  static const cardPad = 14.0;
  static const cardGap = 10.0;
  // Near-square corners everywhere (client, 8 Dec 2026).
  static const rCard = 4.0;
  static const rButton = 4.0;
  static const rChip = 4.0;
  static const rBadge = 2.0;
  static const rSheet = 6.0;
  static const rGridCell = 4.0;
  static const touch = 44.0;
}

/// Type scale from UISpec.md §3. Bangla falls back to Noto Sans Bengali;
/// all figures are tabular.
abstract final class AppText {
  static const sans = 'NotoSans';
  static const mono = 'IBMPlexMono';
  static const bengali = 'NotoSansBengali';

  static TextStyle _s(double size, FontWeight w,
          {Color color = AppColors.ink, String family = sans}) =>
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: const [bengali],
        fontSize: size,
        fontWeight: w,
        // The bundled fonts are variable fonts: drive the weight axis too.
        fontVariations: [FontVariation('wght', w.value.toDouble())],
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
        height: 1.3,
      );

  static final display = _s(30, FontWeight.w700);
  static final amountL = _s(24, FontWeight.w700);
  static final title = _s(18, FontWeight.w600);
  static final titleSignIn = _s(22, FontWeight.w600);
  static final section = _s(15, FontWeight.w600);
  static final body = _s(14, FontWeight.w400);
  static final bodyStrong = _s(14, FontWeight.w600);
  static final button = _s(15, FontWeight.w600);
  static final meta = _s(12, FontWeight.w400, color: AppColors.muted);
  static final micro = _s(11, FontWeight.w500, color: AppColors.muted);
  static final badge = _s(11, FontWeight.w600);
  static final receipt = _s(12, FontWeight.w400, family: mono);
  static final receiptTotal = _s(14, FontWeight.w600, family: mono);
}

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brand,
    onPrimary: AppColors.surface,
    secondary: AppColors.ink,
    onSecondary: AppColors.surface,
    error: AppColors.danger,
    onError: AppColors.surface,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    outline: AppColors.field,
    outlineVariant: AppColors.line,
  );
  final shape8 =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.rButton));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: AppText.sans,
    fontFamilyFallback: const [AppText.bengali],
    dividerColor: AppColors.lineSoft,
    splashFactory: NoSplash.splashFactory,
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.rCard)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: AppText.title,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.surface,
        disabledBackgroundColor: AppColors.disabled,
        disabledForegroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(48),
        textStyle: AppText.button,
        shape: shape8,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.field),
        minimumSize: const Size.fromHeight(48),
        textStyle: AppText.button,
        shape: shape8,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      hintStyle: AppText.body.copyWith(color: AppColors.disabled),
      labelStyle: AppText.meta,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.rButton),
        borderSide: const BorderSide(color: AppColors.field),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.rButton),
        borderSide: const BorderSide(color: AppColors.field),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpace.rButton),
        borderSide: const BorderSide(color: AppColors.brand, width: 2),
      ),
    ),
  );
}
