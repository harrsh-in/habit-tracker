import 'package:material_ui/material_ui.dart';

// The Dusk Indigo palette (user choice): canvas, surface (cards, sheets), elevated (dialogs), hairline (dividers), border (unselected outlines, darker than a divider to reach 3:1).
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
    required this.orange,
    required this.yellow,
  });

  static const light = AppColors._(
    background: Color(0xFFF5F6F8),
    text: Color(0xFF1E222B),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFFFFFFF),
    hairline: Color(0xFFDFE3EC),
    border: Color(0xFF858DA0),
    muted: Color(0xFF555E6E),
    faint: Color(0xFF5F6878),
    cell: Color(0xFFE4E7EE),
    highlight: Color(0xFF34487F),
    onHighlight: Color(0xFFFFFFFF),
    highlightSoft: Color(0xFFE6EBF3),
    done: Color(0xFF116F35),
    doneSoft: Color(0x1F116F35),
    failed: Color(0xFFB91C1C),
    failedSoft: Color(0x1FB91C1C),
    pending: Color(0xFFA04806),
    pendingSoft: Color(0x1FA04806),
    skipped: Color(0xFF0F6A73),
    skippedSoft: Color(0x1F0F6A73),
    edit: Color(0xFF1D4ED8),
    editSoft: Color(0x1F1D4ED8),
    orange: Color(0xFFAD380A),
    yellow: Color(0xFF7A5F00),
  );

  static const dark = AppColors._(
    background: Color(0xFF1B202E),
    text: Color(0xFFF2F4FA),
    surface: Color(0xFF262D40),
    elevated: Color(0xFF262D40),
    hairline: Color(0xFF39425A),
    border: Color(0xFF7A86A4),
    muted: Color(0xFFC6CEE1),
    faint: Color(0xFFA9B3CA),
    cell: Color(0xFF38415A),
    highlight: Color(0xFF93ABFA),
    onHighlight: Color(0xFF14161C),
    highlightSoft: Color(0xFF303A56),
    done: Color(0xFF4ADE80),
    doneSoft: Color(0x2E4ADE80),
    failed: Color(0xFFFF6270),
    // Solid, as a see-through red turns pink on the blue surfaces.
    failedSoft: Color(0xFF4A1F2E),
    pending: Color(0xFFFBBF24),
    pendingSoft: Color(0x2EFBBF24),
    skipped: Color(0xFF5CD0DC),
    skippedSoft: Color(0x2E5CD0DC),
    edit: Color(0xFF7DB7FF),
    editSoft: Color(0x2E7DB7FF),
    orange: Color(0xFFFFA25C),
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
  // Fainter than [muted], for what cannot be tapped (days out of range) or has not come yet. Still 4.5:1 or more on every surface and on [cell] (user choice).
  final Color faint;
  // Soft fill for date cells and chips: a small step away from the surface under it.
  final Color cell;

  // [highlight] is the accent, dusk indigo (user choice): what is selected, progress bars and what to tap next. [onHighlight] goes on top of it and [highlightSoft] is its tint, also for the track under a bar.
  final Color highlight;
  final Color onHighlight;
  final Color highlightSoft;

  // Colors with a fixed meaning (user choice): the status colors (done green, failed red, pending amber, skipped teal, away from the accent) and the swipe actions of a list row (delete is red like [failed], edit is blue), each with a soft fill behind it. [pending] shows on the habit detail screens, the entry sheet and the time chip of an item that is due now: the status disc of the Today list keeps its grey clock for a day with no result.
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

  // Priority P2.
  final Color orange;

  // Priority P3. P1 shares [failed] (`priorities.dart`). Dark mustard in light, as bright yellow text cannot be read on white.
  final Color yellow;

  // The soft fill behind an icon or text in [color].
  Color soft(Color color) => color.withValues(alpha: 0.15);

  // [color], which the user can pick freely, moved towards the text color so that small text in it can be read.
  Color readable(Color color) => Color.lerp(color, text, 0.6) ?? text;

  // The fill of a chip with [readable] text in [color]. Made from [color] itself, as a tint of the text would lose the color.
  Color readableSoft(Color color) => color.withValues(alpha: 0.3);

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
      orange: mix((colors) => colors.orange),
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
