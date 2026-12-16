import 'package:material_ui/material_ui.dart';

/// Semantic color tokens, registered on `ThemeData.extensions` and read with
/// `context.colors.<token>`. Widgets never use `Colors.*` or `Color(0x…)`.
///
/// To change the palette, edit [light] and [dark] only. To add a token, add
/// the field, both palette values, and the `copyWith` / `lerp` lines.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
  });

  /// Brand color: primary buttons, links, selected states.
  final Color primary;
  final Color onPrimary;

  /// Second brand color: accents and hero gradients.
  final Color secondary;
  final Color onSecondary;

  /// Scaffold background.
  final Color background;

  /// Cards, sheets, dialogs, inputs.
  final Color surface;

  /// Subtle fills: image placeholders, chips, pressed rows.
  final Color surfaceMuted;

  final Color textPrimary;

  /// Captions, hints, metadata.
  final Color textSecondary;

  /// Outlines and dividers.
  final Color border;

  final Color error;
  final Color onError;
  final Color success;
  final Color warning;

  /// Brand moments (splash, hero headers). Starts with the color of the
  /// native launch screen (flutter_native_splash.yaml), so the hand-over to
  /// the Flutter splash is seamless; the same in light and dark themes.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF007A3D), Color(0xFF004526)],
  );

  /// Text and icons on [brandGradient].
  static const Color onBrand = Color(0xFFFFFFFF);

  /// Full-screen media (the image viewer): black in both themes, so photos
  /// keep their true colors.
  static const Color mediaBackdrop = Color(0xFF000000);

  /// Icons and progress on [mediaBackdrop].
  static const Color onMediaBackdrop = Color(0xFFFFFFFF);

  static const AppColors light = AppColors(
    primary: Color(0xFF006C35),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF1A7F4A),
    onSecondary: Color(0xFFFFFFFF),
    background: Color(0xFFFAFBF9),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3F6F2),
    textPrimary: Color(0xFF0B1F14),
    textSecondary: Color(0xFF4A5A4F),
    border: Color(0xFFE3E8E1),
    error: Color(0xFFC2181A),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF059669),
    warning: Color(0xFFCA8A04),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFF2DB572),
    onPrimary: Color(0xFF0A0F0C),
    secondary: Color(0xFF1A4A2E),
    onSecondary: Color(0xFFF5F7F4),
    background: Color(0xFF0A0F0C),
    surface: Color(0xFF101814),
    surfaceMuted: Color(0xFF142019),
    textPrimary: Color(0xFFF5F7F4),
    textSecondary: Color(0xFF9BA89E),
    border: Color(0xFF1F2A23),
    error: Color(0xFFF56B6B),
    onError: Color(0xFF0A0F0C),
    success: Color(0xFF10B981),
    warning: Color(0xFFFBBF24),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? error,
    Color? onError,
    Color? success,
    Color? warning,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}
