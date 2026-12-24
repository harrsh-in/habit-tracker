import 'package:material_ui/material_ui.dart';

// The palette (user choice): one blue accent for both themes, on plain grey surfaces, as a blue screen would hide it. Every other color drawn on a surface is a darker shade in light and a lighter shade in dark (user rule).
class AppColors extends ThemeExtension<AppColors> {
  const AppColors._({
    required this.background,
    required this.surface,
    required this.subtle,
    required this.border,
    required this.text,
    required this.muted,
    required this.faint,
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
    required this.orange,
    required this.orangeSoft,
  });

  static const light = AppColors._(
    background: Color(0xFFF3F4F6),
    surface: Color(0xFFFFFFFF),
    subtle: Color(0xFFE4E6EA),
    border: Color(0xFF82868F),
    text: Color(0xFF17181C),
    muted: Color(0xFF52555D),
    faint: Color(0xFF5E626B),
    highlightSoft: Color(0xFFDBE8FF),
    done: Color(0xFF0A7434),
    doneSolid: Color(0xFF149A44),
    doneSoft: Color(0xFFCDF4D8),
    failed: Color(0xFFC8141E),
    failedSolid: Color(0xFFDC2626),
    failedSoft: Color(0xFFFFDFDE),
    pending: Color(0xFF855200),
    pendingSolid: Color(0xFFC27700),
    pendingSoft: Color(0xFFFFE8A6),
    skipped: Color(0xFF6A2BC4),
    skippedSolid: Color(0xFF7C3AED),
    skippedSoft: Color(0xFFEBDFFF),
    orange: Color(0xFFAB4000),
    orangeSoft: Color(0xFFFFE2D1),
  );

  static const dark = AppColors._(
    background: Color(0xFF18191C),
    surface: Color(0xFF242529),
    subtle: Color(0xFF37393F),
    border: Color(0xFF858993),
    text: Color(0xFFF5F6F8),
    muted: Color(0xFFC2C5CC),
    faint: Color(0xFFABAEB7),
    highlightSoft: Color(0xFF122B52),
    done: Color(0xFF41DE7E),
    doneSolid: Color(0xFF2CC768),
    doneSoft: Color(0xFF0F5230),
    failed: Color(0xFFFF6B66),
    failedSolid: Color(0xFFF04A46),
    failedSoft: Color(0xFF641322),
    pending: Color(0xFFFFC233),
    pendingSolid: Color(0xFFFFC233),
    pendingSoft: Color(0xFF573D00),
    skipped: Color(0xFFC3A1FF),
    skippedSolid: Color(0xFFA488FA),
    skippedSoft: Color(0xFF4A2A8C),
    orange: Color(0xFFFF9647),
    orangeSoft: Color(0xFF6B2F07),
  );

  static AppColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  // The screen.
  final Color background;
  // What lies on the screen: bottom bar, cards, sheets, dialogs.
  final Color surface;
  // Dividers and quiet fills, such as date cells and grey chips: a small step away from what is under it.
  final Color subtle;
  // Outlines of what can be tapped, at 3:1.
  final Color border;
  final Color text;
  final Color muted;
  // Fainter than [muted], for what cannot be tapped (days out of range) or has not come yet. Still 4.5:1 or more on every surface and on [subtle] (user choice).
  final Color faint;

  // The accent, the same in both themes (user choice): what is selected, progress bars and what to tap next. Only for fills, bars and outlines, never for text or thin icons, as no single shade is easy to read in both themes. [highlightSoft] is its tint, also for the track under a bar.
  Color get highlight => const Color(0xFF1F6FEB);
  Color get onHighlight => const Color(0xFFFFFFFF);
  final Color highlightSoft;

  // The status colors have a fixed meaning (user choice): done green, failed red, pending amber, skipped violet, as blue is the accent. Each has a shade for text, a solid one for shapes such as the ring, bars and outlines, which need only 3:1 and can be livelier, and an opaque soft fill, as a see-through one turns grey. [failed] is also delete, and priority P1. [pending] is also priority P3. A pending item on the Today list keeps its grey clock.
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

  // Between [failed] and [pending]: priority P2, a low score, a fair password.
  final Color orange;
  final Color orangeSoft;

  // The soft fill behind text in [color], one of the colors a chip can have.
  Color soft(Color color) {
    final fills = {
      done: doneSoft,
      failed: failedSoft,
      pending: pendingSoft,
      orange: orangeSoft,
    };
    return fills[color] ?? subtle;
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
      surface: mix((colors) => colors.surface),
      subtle: mix((colors) => colors.subtle),
      border: mix((colors) => colors.border),
      text: mix((colors) => colors.text),
      muted: mix((colors) => colors.muted),
      faint: mix((colors) => colors.faint),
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
      orange: mix((colors) => colors.orange),
      orangeSoft: mix((colors) => colors.orangeSoft),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ?? AppColors.of(theme.brightness);
  }
}
