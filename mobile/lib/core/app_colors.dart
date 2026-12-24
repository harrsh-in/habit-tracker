import 'package:material_ui/material_ui.dart';

// The Dusk Indigo palette (user choice), with one hue for the accent in both themes: canvas, surface (cards, sheets), elevated (dialogs), hairline (dividers), border (unselected outlines, darker than a divider to reach 3:1).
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
    required this.doneSolid,
    required this.doneSoft,
    required this.failed,
    required this.failedSolid,
    required this.failedSoft,
    required this.pending,
    required this.pendingSolid,
    required this.pendingSoft,
    required this.skipped,
    required this.skippedSolid,
    required this.skippedSoft,
    required this.edit,
    required this.editSoft,
    required this.orange,
    required this.orangeSoft,
    required this.yellow,
    required this.yellowSoft,
  });

  static const light = AppColors._(
    background: Color(0xFFF6F7FC),
    text: Color(0xFF1E222B),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFFFFFFF),
    hairline: Color(0xFFDFE3F0),
    border: Color(0xFF858DA0),
    muted: Color(0xFF555E6E),
    faint: Color(0xFF5F6878),
    cell: Color(0xFFE6E9F4),
    highlight: Color(0xFF5350DB),
    onHighlight: Color(0xFFFFFFFF),
    highlightSoft: Color(0xFFE5E6FE),
    done: Color(0xFF00752F),
    doneSolid: Color(0xFF16A249),
    doneSoft: Color(0xFFC6F3CE),
    failed: Color(0xFFC5111D),
    failedSolid: Color(0xFFD71A21),
    failedSoft: Color(0xFFFFDBD8),
    pending: Color(0xFF8A5A00),
    pendingSolid: Color(0xFFC87D00),
    pendingSoft: Color(0xFFFFE59B),
    skipped: Color(0xFF00659A),
    skippedSolid: Color(0xFF0A8FD8),
    skippedSoft: Color(0xFFC4E6FF),
    edit: Color(0xFF1D4ED8),
    editSoft: Color(0x1F1D4ED8),
    orange: Color(0xFFAE4400),
    orangeSoft: Color(0xFFFFDFCC),
    yellow: Color(0xFF6F6000),
    yellowSoft: Color(0xFFF5F0AC),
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
    highlight: Color(0xFFA9ABFF),
    onHighlight: Color(0xFF14161C),
    highlightSoft: Color(0xFF353A68),
    done: Color(0xFF4ADE80),
    doneSolid: Color(0xFF2FC868),
    doneSoft: Color(0xFF1B4A35),
    failed: Color(0xFFFF6E64),
    failedSolid: Color(0xFFF4443E),
    failedSoft: Color(0xFF521D22),
    pending: Color(0xFFFBBF24),
    pendingSolid: Color(0xFFFBBF24),
    pendingSoft: Color(0xFF4D3E17),
    skipped: Color(0xFF56C7FA),
    skippedSolid: Color(0xFF2FB1EE),
    skippedSoft: Color(0xFF17465F),
    edit: Color(0xFF7DB7FF),
    editSoft: Color(0x2E7DB7FF),
    orange: Color(0xFFFF9F55),
    orangeSoft: Color(0xFF54331F),
    yellow: Color(0xFFFDE047),
    yellowSoft: Color(0xFF47431F),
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

  // Colors with a fixed meaning (user choice): the status colors (done green, failed red, pending amber, skipped sky blue) and the swipe actions of a list row (delete is red like [failed], edit is blue), each with a soft fill behind it. A status also has a solid shade for shapes with no text, such as the ring, bars and outlines: they need only 3:1, so it can be brighter than the shade for text. The soft fills of a status are opaque, as a see-through one turns grey. [pending] shows on the habit detail screens, the entry sheet and the time chip of an item that is due now: the status disc of the Today list keeps its grey clock for a day with no result.
  final Color done;
  final Color doneSolid;
  final Color doneSoft;
  final Color failed;
  final Color failedSolid;
  final Color failedSoft;
  final Color pending;
  final Color pendingSolid;
  final Color pendingSoft;
  final Color skipped;
  final Color skippedSolid;
  final Color skippedSoft;
  final Color edit;
  final Color editSoft;

  // Priority P2.
  final Color orange;
  final Color orangeSoft;

  // Priority P3. P1 shares [failed] (`priorities.dart`). Dark mustard in light, as bright yellow text cannot be read on white.
  final Color yellow;
  final Color yellowSoft;

  // The soft fill behind text in [color], one of the colors a chip can have.
  Color soft(Color color) {
    final fills = {
      done: doneSoft,
      failed: failedSoft,
      pending: pendingSoft,
      orange: orangeSoft,
      yellow: yellowSoft,
    };
    return fills[color] ?? cell;
  }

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
      doneSolid: mix((colors) => colors.doneSolid),
      doneSoft: mix((colors) => colors.doneSoft),
      failed: mix((colors) => colors.failed),
      failedSolid: mix((colors) => colors.failedSolid),
      failedSoft: mix((colors) => colors.failedSoft),
      pending: mix((colors) => colors.pending),
      pendingSolid: mix((colors) => colors.pendingSolid),
      pendingSoft: mix((colors) => colors.pendingSoft),
      skipped: mix((colors) => colors.skipped),
      skippedSolid: mix((colors) => colors.skippedSolid),
      skippedSoft: mix((colors) => colors.skippedSoft),
      edit: mix((colors) => colors.edit),
      editSoft: mix((colors) => colors.editSoft),
      orange: mix((colors) => colors.orange),
      orangeSoft: mix((colors) => colors.orangeSoft),
      yellow: mix((colors) => colors.yellow),
      yellowSoft: mix((colors) => colors.yellowSoft),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ?? AppColors.of(theme.brightness);
  }
}
