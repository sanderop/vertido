import 'package:material_ui/material_ui.dart';

/// Loza esmaltada: blanco frío, borde cobalto, y café solo donde hay café.
/// Un acento, una familia de grises, un radio.
class Colores extends ThemeExtension<Colores> {
  const Colores({
    required this.fondo,
    required this.superficie,
    required this.tinta,
    required this.tenue,
    required this.linea,
    required this.acento,
    required this.sobreAcento,
    required this.cafe,
    required this.error,
  });

  static const claro = Colores(
    fondo: Color(0xFFF1F4F8),
    superficie: Color(0xFFFFFFFF),
    tinta: Color(0xFF16203A),
    tenue: Color(0xFF55607A),
    linea: Color(0xFFD3DAE5),
    acento: Color(0xFF2146B8),
    sobreAcento: Color(0xFFFFFFFF),
    cafe: Color(0xFF7A3418),
    error: Color(0xFFB3261E),
  );

  static const oscuro = Colores(
    fondo: Color(0xFF0F1524),
    superficie: Color(0xFF182036),
    tinta: Color(0xFFEDF1F8),
    tenue: Color(0xFFA7B1C9),
    linea: Color(0xFF2F3B59),
    acento: Color(0xFF9AB2FF),
    sobreAcento: Color(0xFF0F1524),
    cafe: Color(0xFF8F4522),
    error: Color(0xFFFFB4AB),
  );

  final Color fondo, superficie, tinta, tenue, linea;
  final Color acento, sobreAcento, cafe, error;

  @override
  Colores copyWith() => this;

  @override
  Colores lerp(Colores? otro, double t) => t < 0.5 ? this : otro ?? this;
}

extension Estilo on BuildContext {
  Colores get colores => Theme.of(this).extension<Colores>()!;
  TextTheme get textos => Theme.of(this).textTheme;
}

const radio = 12.0;
const margen = 20.0;
const _cifras = [FontFeature.tabularFigures()];

ThemeData tema(Brightness brillo) {
  final c = brillo == Brightness.light ? Colores.claro : Colores.oscuro;
  final forma = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radio),
  );
  TextStyle t(double tam, FontWeight peso, [Color? color]) => TextStyle(
    fontFamily: 'Barlow',
    fontSize: tam,
    fontWeight: peso,
    color: color ?? c.tinta,
    height: 1.25,
    letterSpacing: 0,
    fontFeatures: _cifras,
  );
  const medio = FontWeight.w500, fuerte = FontWeight.w600;
  final textos = TextTheme(
    displayLarge: t(104, fuerte).copyWith(height: 1),
    displayMedium: t(48, fuerte).copyWith(height: 1.05),
    headlineMedium: t(32, fuerte).copyWith(height: 1.1),
    headlineSmall: t(26, fuerte),
    titleLarge: t(22, fuerte),
    titleMedium: t(18, fuerte),
    titleSmall: t(16, fuerte),
    bodyLarge: t(18, medio),
    bodyMedium: t(16, FontWeight.w400),
    bodySmall: t(15, FontWeight.w400, c.tenue),
    labelLarge: t(17, fuerte),
    labelMedium: t(14, medio),
    labelSmall: t(14, medio, c.tenue),
  );
  return ThemeData(
    brightness: brillo,
    fontFamily: 'Barlow',
    textTheme: textos,
    scaffoldBackgroundColor: c.fondo,
    colorScheme: ColorScheme(
      brightness: brillo,
      primary: c.acento,
      onPrimary: c.sobreAcento,
      secondary: c.acento,
      onSecondary: c.sobreAcento,
      secondaryContainer: c.acento,
      onSecondaryContainer: c.sobreAcento,
      error: c.error,
      onError: c.superficie,
      surface: c.superficie,
      onSurface: c.tinta,
      onSurfaceVariant: c.tenue,
      outline: c.linea,
      outlineVariant: c.linea,
      surfaceContainerHighest: c.linea,
    ),
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: c.fondo,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textos.titleLarge,
      titleSpacing: margen,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.superficie,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(textos.labelMedium),
      indicatorShape: forma,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: forma,
        textStyle: textos.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: forma,
        foregroundColor: c.tinta,
        side: BorderSide(color: c.linea),
        textStyle: textos.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: forma,
        textStyle: textos.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: forma,
        backgroundColor: c.superficie,
        foregroundColor: c.tinta,
        selectedBackgroundColor: c.acento,
        selectedForegroundColor: c.sobreAcento,
        side: BorderSide(color: c.linea),
        textStyle: textos.titleSmall,
        minimumSize: const Size(48, 48),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radio)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.superficie,
      shape: forma,
      titleTextStyle: textos.titleLarge,
      contentTextStyle: textos.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: forma,
      backgroundColor: c.tinta,
      contentTextStyle: textos.bodyMedium?.copyWith(color: c.fondo),
      actionTextColor: brillo == Brightness.light
          ? const Color(0xFF9AB2FF)
          : Colores.claro.acento,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radio)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radio),
        borderSide: BorderSide(color: c.tenue),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.sobreAcento : c.tenue,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.acento : c.fondo,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.acento : c.tenue,
      ),
    ),
    dividerTheme: DividerThemeData(color: c.linea, space: 1, thickness: 1),
  );
}
