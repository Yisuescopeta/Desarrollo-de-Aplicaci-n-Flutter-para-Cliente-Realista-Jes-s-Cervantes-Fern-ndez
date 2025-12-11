// Configuración del tema de la aplicación
// Diseño moderno oscuro, elegante y sofisticado

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clase con la configuración de temas de la aplicación
/// Diseño elegante con modo oscuro por defecto
class TemaApp {
  // ============================================
  // PALETA DE COLORES - ELEGANTE Y SOFISTICADA
  // ============================================
  
  // Colores primarios - Azul elegante con toque púrpura
  static const Color colorPrimario = Color(0xFF7C3AED);  // Violeta vibrante
  static const Color colorPrimarioOscuro = Color(0xFF6D28D9);
  static const Color colorPrimarioClaro = Color(0xFFA78BFA);
  static const Color colorPrimarioMuyClaro = Color(0xFFDDD6FE);
  
  // Colores secundarios - Cyan moderno
  static const Color colorSecundario = Color(0xFF06B6D4);
  static const Color colorSecundarioOscuro = Color(0xFF0891B2);
  static const Color colorSecundarioClaro = Color(0xFF22D3EE);
  
  // Colores de acento - Rosa elegante
  static const Color colorAcento = Color(0xFFF472B6);
  static const Color colorAcentoOscuro = Color(0xFFEC4899);
  
  // Colores de estado
  static const Color colorExito = Color(0xFF10B981);
  static const Color colorExitoClaro = Color(0xFF34D399);
  static const Color colorError = Color(0xFFEF4444);
  static const Color colorErrorClaro = Color(0xFFF87171);
  static const Color colorAdvertencia = Color(0xFFF59E0B);
  static const Color colorAdvertenciaClaro = Color(0xFFFBBF24);
  static const Color colorInfo = Color(0xFF3B82F6);
  static const Color colorInfoClaro = Color(0xFF60A5FA);
  
  // Colores de fondo oscuro - Elegante y profundo
  static const Color colorFondoOscuro = Color(0xFF0D0D0F);       // Negro casi puro
  static const Color colorFondoOscuro2 = Color(0xFF131316);      // Negro elevado
  static const Color colorSuperficieOscura = Color(0xFF1A1A1F);  // Superficie principal
  static const Color colorSuperficieOscura2 = Color(0xFF222228); // Superficie elevada
  static const Color colorSuperficieOscura3 = Color(0xFF2A2A32); // Superficie más elevada
  
  // Colores de texto para modo oscuro
  static const Color colorTextoOscuro = Color(0xFFF9FAFB);       // Blanco suave
  static const Color colorTextoSecundarioOscuro = Color(0xFF9CA3AF);
  static const Color colorTextoTerciarioOscuro = Color(0xFF6B7280);
  
  // Bordes para modo oscuro
  static const Color colorBordeOscuro = Color(0xFF2D2D35);
  static const Color colorBordeOscuroClaro = Color(0xFF3D3D47);
  
  // Colores para modo claro (mantener compatibilidad)
  static const Color colorFondo = Color(0xFFF8FAFC);
  static const Color colorSuperficie = Color(0xFFFFFFFF);
  static const Color colorTexto = Color(0xFF1E293B);
  static const Color colorTextoSecundario = Color(0xFF64748B);
  static const Color colorBorde = Color(0xFFE2E8F0);

  // ============================================
  // GRADIENTES ELEGANTES
  // ============================================
  
  static const LinearGradient gradientePrimario = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradienteSecundario = LinearGradient(
    colors: [Color(0xFF06B6D4), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradienteExito = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradienteDashboard = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFA855F7), Color(0xFFF472B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradienteOscuro = LinearGradient(
    colors: [Color(0xFF1A1A1F), Color(0xFF0D0D0F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient gradienteAcento = LinearGradient(
    colors: [Color(0xFFF472B6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============================================
  // SOMBRAS SUTILES (Flat Design)
  // ============================================
  
  static List<BoxShadow> sombraSuave = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> sombraMedia = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> sombraFuerte = [
    BoxShadow(
      color: colorPrimario.withOpacity(0.25),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  
  // Sombras para modo oscuro - más sutiles
  static List<BoxShadow> sombraSuaveOscura = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> sombraMediaOscura = [
    BoxShadow(
      color: Colors.black.withOpacity(0.4),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  // Glow effects para elementos destacados
  static List<BoxShadow> glowPrimario = [
    BoxShadow(
      color: colorPrimario.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> glowSecundario = [
    BoxShadow(
      color: colorSecundario.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 0,
    ),
  ];

  // ============================================
  // BORDES Y ESPACIADO
  // ============================================
  
  static const double radioBotonPequeno = 8.0;
  static const double radioBoton = 12.0;
  static const double radioBotonGrande = 16.0;
  static const double radioTarjeta = 16.0;
  static const double radioTarjetaGrande = 24.0;

  static const double espacioXS = 4.0;
  static const double espacioS = 8.0;
  static const double espacioM = 16.0;
  static const double espacioL = 24.0;
  static const double espacioXL = 32.0;
  static const double espacioXXL = 48.0;

  // ============================================
  // TEMA OSCURO - PRINCIPAL Y ELEGANTE
  // ============================================
  
  static ThemeData get temaOscuro => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // Esquema de colores elegante
    colorScheme: const ColorScheme.dark(
      primary: colorPrimario,
      primaryContainer: colorPrimarioOscuro,
      secondary: colorSecundario,
      secondaryContainer: colorSecundarioOscuro,
      tertiary: colorAcento,
      tertiaryContainer: colorAcentoOscuro,
      surface: colorSuperficieOscura,
      error: colorError,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: colorTextoOscuro,
      onError: Colors.white,
      outline: colorBordeOscuro,
      surfaceContainerHighest: colorSuperficieOscura2,
    ),
    
    // Color de fondo
    scaffoldBackgroundColor: colorFondoOscuro,
    
    // Canvas color para dropdowns y elementos
    canvasColor: colorSuperficieOscura,
    
    // Tipografía elegante
    textTheme: _crearTextTheme(colorTextoOscuro),
    
    // AppBar minimalista
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: colorFondoOscuro,
      foregroundColor: colorTextoOscuro,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colorTextoOscuro,
        letterSpacing: -0.5,
      ),
      iconTheme: const IconThemeData(color: colorTextoOscuro, size: 24),
    ),
    
    // Tarjetas con bordes sutiles
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioTarjeta),
        side: const BorderSide(color: colorBordeOscuro, width: 1),
      ),
      color: colorSuperficieOscura,
      surfaceTintColor: Colors.transparent,
    ),
    
    // Botones elevados elegantes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: colorPrimario,
        foregroundColor: Colors.white,
        disabledBackgroundColor: colorPrimario.withOpacity(0.3),
        disabledForegroundColor: Colors.white.withOpacity(0.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioBoton),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    ),
    
    // Botones de texto
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorPrimarioClaro,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Botones outlined
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorPrimarioClaro,
        side: const BorderSide(color: colorBordeOscuroClaro, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioBoton),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Campos de texto elegantes
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorSuperficieOscura2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorBordeOscuro),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorBordeOscuro),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorPrimario, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorError),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorError, width: 2),
      ),
      labelStyle: GoogleFonts.inter(
        color: colorTextoSecundarioOscuro,
        fontSize: 14,
      ),
      hintStyle: GoogleFonts.inter(
        color: colorTextoTerciarioOscuro,
        fontSize: 14,
      ),
      prefixIconColor: colorTextoSecundarioOscuro,
      suffixIconColor: colorTextoSecundarioOscuro,
    ),
    
    // Floating Action Button
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorPrimario,
      foregroundColor: Colors.white,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    // Bottom Navigation Bar elegante
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: colorSuperficieOscura,
      selectedItemColor: colorPrimario,
      unselectedItemColor: colorTextoTerciarioOscuro,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 12),
    ),
    
    // Navigation Bar (Material 3)
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorSuperficieOscura,
      indicatorColor: colorPrimario.withOpacity(0.15),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorPrimario,
          );
        }
        return GoogleFonts.inter(
          fontSize: 12,
          color: colorTextoTerciarioOscuro,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: colorPrimario, size: 24);
        }
        return const IconThemeData(color: colorTextoTerciarioOscuro, size: 24);
      }),
    ),
    
    // Chips elegantes
    chipTheme: ChipThemeData(
      backgroundColor: colorSuperficieOscura2,
      selectedColor: colorPrimario.withOpacity(0.2),
      labelStyle: GoogleFonts.inter(fontSize: 13, color: colorTextoOscuro),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioBotonPequeno),
        side: const BorderSide(color: colorBordeOscuro),
      ),
    ),
    
    // Divider sutil
    dividerTheme: const DividerThemeData(
      color: colorBordeOscuro,
      thickness: 1,
      space: 1,
    ),
    
    // Dialog elegante
    dialogTheme: DialogThemeData(
      backgroundColor: colorSuperficieOscura,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioTarjetaGrande),
        side: const BorderSide(color: colorBordeOscuro),
      ),
    ),
    
    // Bottom Sheet
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: colorSuperficieOscura,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    
    // SnackBar moderno
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colorSuperficieOscura2,
      contentTextStyle: GoogleFonts.inter(color: colorTextoOscuro),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioBoton),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
    ),
    
    // ListTile
    listTileTheme: const ListTileThemeData(
      iconColor: colorTextoSecundarioOscuro,
      textColor: colorTextoOscuro,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    
    // Icon theme
    iconTheme: const IconThemeData(
      color: colorTextoSecundarioOscuro,
      size: 24,
    ),
    
    // Switch
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorPrimario;
        }
        return colorTextoTerciarioOscuro;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorPrimario.withOpacity(0.3);
        }
        return colorBordeOscuro;
      }),
    ),
    
    // Checkbox
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorPrimario;
        }
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: colorBordeOscuroClaro, width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    ),
    
    // Radio
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorPrimario;
        }
        return colorTextoTerciarioOscuro;
      }),
    ),
    
    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: colorPrimario,
      linearTrackColor: colorBordeOscuro,
      circularTrackColor: colorBordeOscuro,
    ),
    
    // Slider
    sliderTheme: SliderThemeData(
      activeTrackColor: colorPrimario,
      inactiveTrackColor: colorBordeOscuro,
      thumbColor: colorPrimario,
      overlayColor: colorPrimario.withOpacity(0.2),
    ),
    
    // TabBar
    tabBarTheme: const TabBarThemeData(
      labelColor: colorPrimario,
      unselectedLabelColor: colorTextoTerciarioOscuro,
      indicatorColor: colorPrimario,
    ),
    
    // Dropdown
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorSuperficieOscura2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radioBoton),
          borderSide: const BorderSide(color: colorBordeOscuro),
        ),
      ),
    ),
    
    // PopupMenu
    popupMenuTheme: PopupMenuThemeData(
      color: colorSuperficieOscura2,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioBoton),
      ),
    ),
    
    // Tooltip
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorSuperficieOscura3,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: GoogleFonts.inter(color: colorTextoOscuro, fontSize: 12),
    ),
    
    // Scrollbar
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(colorBordeOscuroClaro),
      radius: const Radius.circular(4),
      thickness: WidgetStateProperty.all(6),
    ),
  );

  // ============================================
  // TEMA CLARO (Mantener compatibilidad)
  // ============================================
  
  static ThemeData get temaClaro => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    
    colorScheme: const ColorScheme.light(
      primary: colorPrimario,
      primaryContainer: colorPrimarioMuyClaro,
      secondary: colorSecundario,
      secondaryContainer: colorSecundarioClaro,
      tertiary: colorAcento,
      surface: colorSuperficie,
      error: colorError,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: colorTexto,
      onError: Colors.white,
    ),
    
    scaffoldBackgroundColor: colorFondo,
    textTheme: _crearTextTheme(colorTexto),
    
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: colorSuperficie,
      foregroundColor: colorTexto,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colorTexto,
        letterSpacing: -0.5,
      ),
      iconTheme: const IconThemeData(color: colorTexto),
    ),
    
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioTarjeta),
        side: const BorderSide(color: colorBorde, width: 1),
      ),
      color: colorSuperficie,
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: colorPrimario,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioBoton),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorPrimario,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorPrimario,
        side: const BorderSide(color: colorPrimario, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioBoton),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorFondo,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorBorde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorBorde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorPrimario, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioBoton),
        borderSide: const BorderSide(color: colorError),
      ),
      labelStyle: GoogleFonts.inter(
        color: colorTextoSecundario,
        fontSize: 14,
      ),
      hintStyle: GoogleFonts.inter(
        color: colorTextoSecundario.withOpacity(0.7),
        fontSize: 14,
      ),
    ),
    
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorPrimario,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: colorSuperficie,
      selectedItemColor: colorPrimario,
      unselectedItemColor: colorTextoSecundario,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    
    chipTheme: ChipThemeData(
      backgroundColor: colorFondo,
      selectedColor: colorPrimarioMuyClaro,
      labelStyle: GoogleFonts.inter(fontSize: 13),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioBotonPequeno),
      ),
    ),
    
    dividerTheme: const DividerThemeData(
      color: colorBorde,
      thickness: 1,
      space: 1,
    ),
    
    dialogTheme: DialogThemeData(
      backgroundColor: colorSuperficie,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioTarjetaGrande),
      ),
    ),
    
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colorTexto,
      contentTextStyle: GoogleFonts.inter(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radioBoton),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );

  // ============================================
  // TIPOGRAFÍA - Inter para UI moderna
  // ============================================
  
  static TextTheme _crearTextTheme(Color colorBase) => TextTheme(
    displayLarge: GoogleFonts.inter(
      fontSize: 56,
      fontWeight: FontWeight.w700,
      color: colorBase,
      letterSpacing: -1.5,
    ),
    displayMedium: GoogleFonts.inter(
      fontSize: 44,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: -1,
    ),
    displaySmall: GoogleFonts.inter(
      fontSize: 36,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: -0.5,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: colorBase,
      letterSpacing: -0.5,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: -0.5,
    ),
    headlineSmall: GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: -0.25,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: -0.25,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: 0,
    ),
    titleSmall: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colorBase,
      letterSpacing: 0,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: colorBase,
      letterSpacing: 0,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: colorBase,
      letterSpacing: 0,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: colorBase,
      letterSpacing: 0,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: colorBase,
      letterSpacing: 0.1,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: colorBase,
      letterSpacing: 0.1,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: colorBase,
      letterSpacing: 0.1,
    ),
  );
}
