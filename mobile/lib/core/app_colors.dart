import 'package:material_ui/material_ui.dart';

// Shades follow Focus Pomodoro: canvas, surface (bottom sheet), elevated (dialog), hairline (dividers), border (unselected outlines).
class AppColors extends ThemeExtension<AppColors> {
  const AppColors._({
    required this.background,
    required this.text,
    required this.surface,
    required this.elevated,
    required this.hairline,
    required this.border,
    required this.muted,
    required this.faint,
    required this.cell,
    required this.highlight,
    required this.onHighlight,
    required this.highlightSoft,
    required this.done,
    required this.doneSoft,
    required this.failed,
    required this.failedSoft,
    required this.pending,
    required this.pendingSoft,
    required this.skipped,
    required this.skippedSoft,
    required this.edit,
    required this.editSoft,
    required this.pink,
    required this.orange,
    required this.teal,
    required this.sky,
    required this.fuchsia,
    required this.tan,
    required this.olive,
    required this.yellow,
  });

  static const light = AppColors._(
    background: Color(0xFFFFFFFF),
    text: Color(0xFF18181B),
    surface: Color(0xFFF4F4F5),
    elevated: Color(0xFFFFFFFF),
    hairline: Color(0xFFE4E4E7),
    border: Color(0xFF85858E),
    muted: Color(0xFF52525B),
    faint: Color(0xFFBCBCC4),
    cell: Color(0xFFECECEF),
    highlight: Color(0xFF6D28D9),
    onHighlight: Color(0xFFFAFAFA),
    highlightSoft: Color(0x146D28D9),
    done: Color(0xFF15803D),
    doneSoft: Color(0x1F15803D),
    failed: Color(0xFFB91C1C),
    failedSoft: Color(0x1FB91C1C),
    pending: Color(0xFFA64B07),
    pendingSoft: Color(0x1FA64B07),
    skipped: Color(0xFF475569),
    skippedSoft: Color(0x1F475569),
    edit: Color(0xFF1D4ED8),
    editSoft: Color(0x1F1D4ED8),
    pink: Color(0xFFBE185D),
    orange: Color(0xFFB23A0A),
    teal: Color(0xFF0E6F67),
    sky: Color(0xFF0369A1),
    fuchsia: Color(0xFFA21CAF),
    tan: Color(0xFF7C4A21),
    olive: Color(0xFF5F6B0E),
    yellow: Color(0xFF7A5F00),
  );

  static const dark = AppColors._(
    background: Color(0xFF09090B),
    text: Color(0xFFFAFAFA),
    surface: Color(0xFF141417),
    elevated: Color(0xFF1E1E24),
    hairline: Color(0xFF27272A),
    border: Color(0xFF6F6F78),
    muted: Color(0xFFA1A1AA),
    faint: Color(0xFF4A4A52),
    cell: Color(0xFF1E1E24),
    highlight: Color(0xFFA78BFA),
    onHighlight: Color(0xFF09090B),
    highlightSoft: Color(0x24A78BFA),
    done: Color(0xFF4ADE80),
    doneSoft: Color(0x2E4ADE80),
    failed: Color(0xFFF87171),
    failedSoft: Color(0x2EF87171),
    pending: Color(0xFFFBBF24),
    pendingSoft: Color(0x2EFBBF24),
    skipped: Color(0xFF94A3B8),
    skippedSoft: Color(0x2E94A3B8),
    edit: Color(0xFF60A5FA),
    editSoft: Color(0x2E60A5FA),
    pink: Color(0xFFF472B6),
    orange: Color(0xFFFB923C),
    teal: Color(0xFF2DD4BF),
    sky: Color(0xFF38BDF8),
    fuchsia: Color(0xFFE879F9),
    tan: Color(0xFFD2A679),
    olive: Color(0xFFBEC95A),
    yellow: Color(0xFFFDE047),
  );

  static AppColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  final Color background;
  final Color text;
  final Color surface;
  final Color elevated;
  final Color hairline;
  final Color border;
  final Color muted;
  // Fainter than [muted], for text that is only context (days of other months).
  final Color faint;
  // Soft fill for date cells: only a step away from the surface under it.
  final Color cell;

  // [highlight] is the accent, violet (user choice): what is selected and what to tap next. [onHighlight] goes on top of it and [highlightSoft] is its tint.
  final Color highlight;
  final Color onHighlight;
  final Color highlightSoft;

  // Colors with a fixed meaning (user choice): the status colors (done green, failed red, pending amber, skipped blue grey) and the swipe actions of a list row (delete is red like [failed], edit is blue), each with a soft fill behind it. [pending] shows on the habit detail screens, the entry sheet and the time chip of an item that is due now: the status disc of the Today list keeps its grey clock for a day with no result.
  final Color done;
  final Color doneSoft;
  final Color failed;
  final Color failedSoft;
  final Color pending;
  final Color pendingSoft;
  final Color skipped;
  final Color skippedSoft;
  final Color edit;
  final Color editSoft;

  // One for each category (`categories.dart`). None is a status color or the accent.
  final Color pink;
  final Color orange;
  final Color teal;
  final Color sky;
  final Color fuchsia;
  final Color tan;
  final Color olive;

  // Priority P3. P1 shares [failed] and P2 shares [orange] (`priorities.dart`). Dark mustard in light, as bright yellow text cannot be read on white.
  final Color yellow;

  // The soft fill behind an icon or text in [color].
  Color soft(Color color) => color.withValues(alpha: 0.15);

  // Flutter asks for it, but the app never changes a single color.
  // coverage:ignore-start
  @override
  AppColors copyWith() => this;
  // coverage:ignore-end

  // Blends every color while the theme switches between light and dark.
  @override
  AppColors lerp(AppColors? other, double t) {
    final end = other ?? this;
    Color mix(Color Function(AppColors colors) pick) =>
        Color.lerp(pick(this), pick(end), t) ?? pick(end);
    return AppColors._(
      background: mix((colors) => colors.background),
      text: mix((colors) => colors.text),
      surface: mix((colors) => colors.surface),
      elevated: mix((colors) => colors.elevated),
      hairline: mix((colors) => colors.hairline),
      border: mix((colors) => colors.border),
      muted: mix((colors) => colors.muted),
      faint: mix((colors) => colors.faint),
      cell: mix((colors) => colors.cell),
      highlight: mix((colors) => colors.highlight),
      onHighlight: mix((colors) => colors.onHighlight),
      highlightSoft: mix((colors) => colors.highlightSoft),
      done: mix((colors) => colors.done),
      doneSoft: mix((colors) => colors.doneSoft),
      failed: mix((colors) => colors.failed),
      failedSoft: mix((colors) => colors.failedSoft),
      pending: mix((colors) => colors.pending),
      pendingSoft: mix((colors) => colors.pendingSoft),
      skipped: mix((colors) => colors.skipped),
      skippedSoft: mix((colors) => colors.skippedSoft),
      edit: mix((colors) => colors.edit),
      editSoft: mix((colors) => colors.editSoft),
      pink: mix((colors) => colors.pink),
      orange: mix((colors) => colors.orange),
      teal: mix((colors) => colors.teal),
      sky: mix((colors) => colors.sky),
      fuchsia: mix((colors) => colors.fuchsia),
      tan: mix((colors) => colors.tan),
      olive: mix((colors) => colors.olive),
      yellow: mix((colors) => colors.yellow),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ?? AppColors.of(theme.brightness);
  }
}
