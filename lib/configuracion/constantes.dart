// Constantes globales de la aplicación
// Configuración de Supabase y valores por defecto

/// Clase con todas las constantes de la aplicación
class Constantes {
  // ============================================
  // CONFIGURACIÓN SUPABASE
  // ============================================
  
  /// URL del proyecto Supabase
  static const String supabaseUrl = 'https://svavlzsuaiiooxlszdnc.supabase.co';
  
  /// Clave anónima de Supabase
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN2YXZsenN1YWlpb294bHN6ZG5jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUzODkwMDYsImV4cCI6MjA4MDk2NTAwNn0.WA2Ho6VZ4kqeH7dcW4ZjpVEA8YuOAtA8bQj_ngI1mOE';

  // ============================================
  // NOMBRES DE TABLAS
  // ============================================
  
  static const String tablaUsuarios = 'usuarios';
  static const String tablaRoles = 'roles';
  static const String tablaProductos = 'productos';
  static const String tablaCategorias = 'categorias';
  static const String tablaVentas = 'ventas';
  static const String tablaDetalleVentas = 'detalle_ventas';
  static const String tablaGastos = 'gastos';
  static const String tablaMetodosPago = 'metodos_pago';
  static const String tablaAlertas = 'alertas';
  static const String tablaConfiguracion = 'configuracion';

  // ============================================
  // ROLES DEL SISTEMA
  // ============================================
  
  static const String rolSuperAdmin = 'superadmin';
  static const String rolDueno = 'dueno';
  static const String rolEmpleado = 'empleado';

  // ============================================
  // CONFIGURACIÓN POR DEFECTO
  // ============================================
  
  /// Moneda por defecto
  static const String monedaDefault = 'EUR';
  
  /// Símbolo de moneda por defecto
  static const String simboloMonedaDefault = '€';
  
  /// Porcentaje de impuesto por defecto
  static const double impuestoDefault = 21.0;
  
  /// Stock mínimo para alertas
  static const int stockMinimoAlerta = 5;

  // ============================================
  // ANIMACIONES
  // ============================================
  
  /// Duración de animaciones cortas
  static const Duration duracionAnimacionCorta = Duration(milliseconds: 200);
  
  /// Duración de animaciones medias
  static const Duration duracionAnimacionMedia = Duration(milliseconds: 350);
  
  /// Duración de animaciones largas
  static const Duration duracionAnimacionLarga = Duration(milliseconds: 500);

  // ============================================
  // PAGINACIÓN
  // ============================================
  
  /// Elementos por página
  static const int elementosPorPagina = 20;

  // ============================================
  // FORMATOS
  // ============================================
  
  /// Formato de fecha
  static const String formatoFecha = 'dd/MM/yyyy';
  
  /// Formato de fecha y hora
  static const String formatoFechaHora = 'dd/MM/yyyy HH:mm';
  
  /// Formato de hora
  static const String formatoHora = 'HH:mm';

  // ============================================
  // EXPRESIONES REGULARES
  // ============================================
  
  /// Regex para validar email
  static final RegExp regexEmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  
  /// Regex para validar teléfono
  static final RegExp regexTelefono = RegExp(
    r'^\+?[0-9]{9,15}$',
  );

  // ============================================
  // MENSAJES
  // ============================================
  
  static const String mensajeErrorGeneral = 'Ha ocurrido un error. Inténtalo de nuevo.';
  static const String mensajeErrorConexion = 'Error de conexión. Verifica tu internet.';
  static const String mensajeExitoGuardado = 'Guardado correctamente';
  static const String mensajeExitoEliminado = 'Eliminado correctamente';
}

/// Extensión para formatear moneda
extension FormatoMoneda on double {
  String aMoneda([String simbolo = '€']) {
    return '$simbolo ${toStringAsFixed(2)}';
  }
}

/// Extensión para formatear porcentaje
extension FormatoPorcentaje on double {
  String aPorcentaje() {
    return '${toStringAsFixed(1)}%';
  }
}
