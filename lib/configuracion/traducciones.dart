// Archivo de traducciones para la aplicación
// Contiene todos los textos en español e inglés

/// Clase que contiene todas las traducciones de la aplicación
class Traducciones {
  // Mapa de traducciones: clave -> {es: texto_español, en: texto_inglés}
  static const Map<String, Map<String, String>> _textos = {
    // ============================================
    // GENERAL
    // ============================================
    'app_name': {'es': 'MarketMove S.L', 'en': 'MarketMove S.L'},
    'loading': {'es': 'Cargando...', 'en': 'Loading...'},
    'error': {'es': 'Error', 'en': 'Error'},
    'success': {'es': 'Éxito', 'en': 'Success'},
    'cancel': {'es': 'Cancelar', 'en': 'Cancel'},
    'save': {'es': 'Guardar', 'en': 'Save'},
    'delete': {'es': 'Eliminar', 'en': 'Delete'},
    'edit': {'es': 'Editar', 'en': 'Edit'},
    'add': {'es': 'Añadir', 'en': 'Add'},
    'search': {'es': 'Buscar', 'en': 'Search'},
    'filter': {'es': 'Filtrar', 'en': 'Filter'},
    'all': {'es': 'Todos', 'en': 'All'},
    'yes': {'es': 'Sí', 'en': 'Yes'},
    'no': {'es': 'No', 'en': 'No'},
    'confirm': {'es': 'Confirmar', 'en': 'Confirm'},
    'back': {'es': 'Volver', 'en': 'Back'},
    'next': {'es': 'Siguiente', 'en': 'Next'},
    'close': {'es': 'Cerrar', 'en': 'Close'},
    'retry': {'es': 'Reintentar', 'en': 'Retry'},
    'no_data': {'es': 'Sin datos', 'en': 'No data'},
    'optional': {'es': 'Opcional', 'en': 'Optional'},
    'required': {'es': 'Requerido', 'en': 'Required'},
    
    // ============================================
    // AUTENTICACIÓN
    // ============================================
    'login': {'es': 'Iniciar Sesión', 'en': 'Log In'},
    'logout': {'es': 'Cerrar Sesión', 'en': 'Log Out'},
    'register': {'es': 'Registrarse', 'en': 'Sign Up'},
    'email': {'es': 'Correo electrónico', 'en': 'Email'},
    'password': {'es': 'Contraseña', 'en': 'Password'},
    'confirm_password': {'es': 'Confirmar contraseña', 'en': 'Confirm password'},
    'forgot_password': {'es': '¿Olvidaste tu contraseña?', 'en': 'Forgot your password?'},
    'reset_password': {'es': 'Restablecer contraseña', 'en': 'Reset password'},
    'change_password': {'es': 'Cambiar contraseña', 'en': 'Change password'},
    'new_password': {'es': 'Nueva contraseña', 'en': 'New password'},
    'login_with_google': {'es': 'Continuar con Google', 'en': 'Continue with Google'},
    'login_with_phone': {'es': 'Continuar con teléfono', 'en': 'Continue with phone'},
    'no_account': {'es': '¿No tienes cuenta?', 'en': "Don't have an account?"},
    'have_account': {'es': '¿Ya tienes cuenta?', 'en': 'Already have an account?'},
    'welcome_back': {'es': '¡Bienvenido de nuevo!', 'en': 'Welcome back!'},
    'create_account': {'es': 'Crear cuenta', 'en': 'Create account'},
    'login_success': {'es': 'Sesión iniciada correctamente', 'en': 'Logged in successfully'},
    'logout_confirm': {'es': '¿Estás seguro de que deseas cerrar tu sesión?', 'en': 'Are you sure you want to log out?'},
    'session_expired': {'es': 'Sesión expirada', 'en': 'Session expired'},
    
    // ============================================
    // NAVEGACIÓN / MENÚ
    // ============================================
    'dashboard': {'es': 'Panel', 'en': 'Dashboard'},
    'sales': {'es': 'Ventas', 'en': 'Sales'},
    'expenses': {'es': 'Gastos', 'en': 'Expenses'},
    'products': {'es': 'Productos', 'en': 'Products'},
    'reports': {'es': 'Reportes', 'en': 'Reports'},
    'users': {'es': 'Usuarios', 'en': 'Users'},
    'settings': {'es': 'Configuración', 'en': 'Settings'},
    'profile': {'es': 'Perfil', 'en': 'Profile'},
    'alerts': {'es': 'Alertas', 'en': 'Alerts'},
    'categories': {'es': 'Categorías', 'en': 'Categories'},
    
    // ============================================
    // DASHBOARD
    // ============================================
    'today_earnings': {'es': 'Ganancias de hoy', 'en': "Today's earnings"},
    'total_sales': {'es': 'Ventas totales', 'en': 'Total sales'},
    'total_expenses': {'es': 'Gastos totales', 'en': 'Total expenses'},
    'net_profit': {'es': 'Ganancia neta', 'en': 'Net profit'},
    'monthly_comparison': {'es': 'Comparativa mensual', 'en': 'Monthly comparison'},
    'low_stock_alerts': {'es': 'Alertas de stock bajo', 'en': 'Low stock alerts'},
    'recent_sales': {'es': 'Ventas recientes', 'en': 'Recent sales'},
    'recent_expenses': {'es': 'Gastos recientes', 'en': 'Recent expenses'},
    'quick_actions': {'es': 'Acciones rápidas', 'en': 'Quick actions'},
    'new_sale': {'es': 'Nueva venta', 'en': 'New sale'},
    'new_expense': {'es': 'Nuevo gasto', 'en': 'New expense'},
    'view_all': {'es': 'Ver todo', 'en': 'View all'},
    'this_month': {'es': 'Este mes', 'en': 'This month'},
    'last_month': {'es': 'Mes anterior', 'en': 'Last month'},
    'today': {'es': 'Hoy', 'en': 'Today'},
    'yesterday': {'es': 'Ayer', 'en': 'Yesterday'},
    'this_week': {'es': 'Esta semana', 'en': 'This week'},
    'last_7_days': {'es': 'Últimos 7 días', 'en': 'Last 7 days'},
    'last_30_days': {'es': 'Últimos 30 días', 'en': 'Last 30 days'},
    'custom_range': {'es': 'Rango personalizado', 'en': 'Custom range'},
    
    // ============================================
    // VENTAS
    // ============================================
    'sale': {'es': 'Venta', 'en': 'Sale'},
    'sale_number': {'es': 'Nº de venta', 'en': 'Sale #'},
    'add_sale': {'es': 'Añadir venta', 'en': 'Add sale'},
    'edit_sale': {'es': 'Editar venta', 'en': 'Edit sale'},
    'sale_details': {'es': 'Detalles de venta', 'en': 'Sale details'},
    'sale_date': {'es': 'Fecha de venta', 'en': 'Sale date'},
    'subtotal': {'es': 'Subtotal', 'en': 'Subtotal'},
    'taxes': {'es': 'Impuestos', 'en': 'Taxes'},
    'discount': {'es': 'Descuento', 'en': 'Discount'},
    'total': {'es': 'Total', 'en': 'Total'},
    'payment_method': {'es': 'Método de pago', 'en': 'Payment method'},
    'comments': {'es': 'Comentarios', 'en': 'Comments'},
    'add_product': {'es': 'Añadir producto', 'en': 'Add product'},
    'select_product': {'es': 'Seleccionar producto', 'en': 'Select product'},
    'quantity': {'es': 'Cantidad', 'en': 'Quantity'},
    'unit_price': {'es': 'Precio unitario', 'en': 'Unit price'},
    'no_sales': {'es': 'No hay ventas', 'en': 'No sales'},
    'no_sales_message': {'es': 'Aún no has registrado ninguna venta', 'en': "You haven't recorded any sales yet"},
    'sale_created': {'es': 'Venta creada correctamente', 'en': 'Sale created successfully'},
    'sale_updated': {'es': 'Venta actualizada correctamente', 'en': 'Sale updated successfully'},
    'sale_deleted': {'es': 'Venta eliminada correctamente', 'en': 'Sale deleted successfully'},
    'completed': {'es': 'Completada', 'en': 'Completed'},
    'pending': {'es': 'Pendiente', 'en': 'Pending'},
    'cancelled': {'es': 'Cancelada', 'en': 'Cancelled'},
    
    // ============================================
    // GASTOS
    // ============================================
    'expense': {'es': 'Gasto', 'en': 'Expense'},
    'expense_number': {'es': 'Nº de gasto', 'en': 'Expense #'},
    'add_expense': {'es': 'Añadir gasto', 'en': 'Add expense'},
    'edit_expense': {'es': 'Editar gasto', 'en': 'Edit expense'},
    'expense_details': {'es': 'Detalles del gasto', 'en': 'Expense details'},
    'expense_date': {'es': 'Fecha del gasto', 'en': 'Expense date'},
    'amount': {'es': 'Importe', 'en': 'Amount'},
    'description': {'es': 'Descripción', 'en': 'Description'},
    'category': {'es': 'Categoría', 'en': 'Category'},
    'attach_photo': {'es': 'Adjuntar foto', 'en': 'Attach photo'},
    'receipt_photo': {'es': 'Foto del recibo', 'en': 'Receipt photo'},
    'no_expenses': {'es': 'No hay gastos', 'en': 'No expenses'},
    'no_expenses_message': {'es': 'Aún no has registrado ningún gasto', 'en': "You haven't recorded any expenses yet"},
    'expense_created': {'es': 'Gasto creado correctamente', 'en': 'Expense created successfully'},
    'expense_updated': {'es': 'Gasto actualizado correctamente', 'en': 'Expense updated successfully'},
    'expense_deleted': {'es': 'Gasto eliminado correctamente', 'en': 'Expense deleted successfully'},
    
    // ============================================
    // PRODUCTOS
    // ============================================
    'product': {'es': 'Producto', 'en': 'Product'},
    'add_product_title': {'es': 'Añadir producto', 'en': 'Add product'},
    'edit_product': {'es': 'Editar producto', 'en': 'Edit product'},
    'product_details': {'es': 'Detalles del producto', 'en': 'Product details'},
    'product_name': {'es': 'Nombre del producto', 'en': 'Product name'},
    'price': {'es': 'Precio', 'en': 'Price'},
    'cost': {'es': 'Costo', 'en': 'Cost'},
    'stock': {'es': 'Stock', 'en': 'Stock'},
    'min_stock': {'es': 'Stock mínimo', 'en': 'Minimum stock'},
    'barcode': {'es': 'Código de barras', 'en': 'Barcode'},
    'scan_barcode': {'es': 'Escanear código', 'en': 'Scan barcode'},
    'product_image': {'es': 'Imagen del producto', 'en': 'Product image'},
    'no_products': {'es': 'No hay productos', 'en': 'No products'},
    'no_products_message': {'es': 'Aún no has añadido ningún producto', 'en': "You haven't added any products yet"},
    'product_created': {'es': 'Producto creado correctamente', 'en': 'Product created successfully'},
    'product_updated': {'es': 'Producto actualizado correctamente', 'en': 'Product updated successfully'},
    'product_deleted': {'es': 'Producto eliminado correctamente', 'en': 'Product deleted successfully'},
    'low_stock': {'es': 'Stock bajo', 'en': 'Low stock'},
    'out_of_stock': {'es': 'Sin stock', 'en': 'Out of stock'},
    'in_stock': {'es': 'En stock', 'en': 'In stock'},
    'units': {'es': 'unidades', 'en': 'units'},
    'margin': {'es': 'Margen', 'en': 'Margin'},
    'active': {'es': 'Activo', 'en': 'Active'},
    'inactive': {'es': 'Inactivo', 'en': 'Inactive'},
    'total_products': {'es': 'Total productos', 'en': 'Total products'},
    'inventory_value': {'es': 'Valor inventario', 'en': 'Inventory value'},
    
    // ============================================
    // REPORTES
    // ============================================
    'report': {'es': 'Reporte', 'en': 'Report'},
    'generate_report': {'es': 'Generar reporte', 'en': 'Generate report'},
    'export_excel': {'es': 'Exportar a Excel', 'en': 'Export to Excel'},
    'send_email': {'es': 'Enviar por email', 'en': 'Send by email'},
    'export_options': {'es': 'Opciones de exportación', 'en': 'Export options'},
    'date_range': {'es': 'Rango de fechas', 'en': 'Date range'},
    'from_date': {'es': 'Desde', 'en': 'From'},
    'to_date': {'es': 'Hasta', 'en': 'To'},
    'summary': {'es': 'Resumen', 'en': 'Summary'},
    'details': {'es': 'Detalles', 'en': 'Details'},
    'chart': {'es': 'Gráfico', 'en': 'Chart'},
    'income': {'es': 'Ingresos', 'en': 'Income'},
    'profit': {'es': 'Ganancia', 'en': 'Profit'},
    'loss': {'es': 'Pérdida', 'en': 'Loss'},
    'average_sale': {'es': 'Venta promedio', 'en': 'Average sale'},
    'best_selling': {'es': 'Más vendido', 'en': 'Best selling'},
    'export_success': {'es': 'Exportación exitosa', 'en': 'Export successful'},
    'email_sent': {'es': 'Email enviado correctamente', 'en': 'Email sent successfully'},
    
    // ============================================
    // USUARIOS
    // ============================================
    'user': {'es': 'Usuario', 'en': 'User'},
    'add_user': {'es': 'Añadir usuario', 'en': 'Add user'},
    'edit_user': {'es': 'Editar usuario', 'en': 'Edit user'},
    'user_details': {'es': 'Detalles del usuario', 'en': 'User details'},
    'name': {'es': 'Nombre', 'en': 'Name'},
    'last_name': {'es': 'Apellido', 'en': 'Last name'},
    'full_name': {'es': 'Nombre completo', 'en': 'Full name'},
    'phone': {'es': 'Teléfono', 'en': 'Phone'},
    'role': {'es': 'Rol', 'en': 'Role'},
    'change_role': {'es': 'Cambiar rol', 'en': 'Change role'},
    'superadmin': {'es': 'Super Admin', 'en': 'Super Admin'},
    'owner': {'es': 'Dueño', 'en': 'Owner'},
    'employee': {'es': 'Empleado', 'en': 'Employee'},
    'activate': {'es': 'Activar', 'en': 'Activate'},
    'deactivate': {'es': 'Desactivar', 'en': 'Deactivate'},
    'active_users': {'es': 'Usuarios activos', 'en': 'Active users'},
    'inactive_users': {'es': 'Usuarios inactivos', 'en': 'Inactive users'},
    'no_users': {'es': 'No hay usuarios', 'en': 'No users'},
    'user_created': {'es': 'Usuario creado correctamente', 'en': 'User created successfully'},
    'user_updated': {'es': 'Usuario actualizado correctamente', 'en': 'User updated successfully'},
    'user_deleted': {'es': 'Usuario eliminado correctamente', 'en': 'User deleted successfully'},
    'role_changed': {'es': 'Rol cambiado correctamente', 'en': 'Role changed successfully'},
    'member_since': {'es': 'Miembro desde', 'en': 'Member since'},
    'last_access': {'es': 'Último acceso', 'en': 'Last access'},
    
    // ============================================
    // PERFIL
    // ============================================
    'personal_info': {'es': 'Información Personal', 'en': 'Personal Information'},
    'activity': {'es': 'Actividad', 'en': 'Activity'},
    'status': {'es': 'Estado', 'en': 'Status'},
    'language': {'es': 'Idioma', 'en': 'Language'},
    'select_language': {'es': 'Seleccionar idioma', 'en': 'Select language'},
    'choose_language': {'es': 'Elige el idioma de la aplicación', 'en': 'Choose the app language'},
    'spanish': {'es': 'Español', 'en': 'Spanish'},
    'english': {'es': 'Inglés', 'en': 'English'},
    'language_changed': {'es': 'Idioma cambiado a Español', 'en': 'Language changed to English'},
    'notifications': {'es': 'Notificaciones', 'en': 'Notifications'},
    'configure_preferences': {'es': 'Configura tus preferencias', 'en': 'Configure your preferences'},
    'help_support': {'es': 'Ayuda y soporte', 'en': 'Help & support'},
    'help_center': {'es': 'Centro de ayuda', 'en': 'Help center'},
    'update_password': {'es': 'Actualiza tu contraseña de acceso', 'en': 'Update your access password'},
    'sign_out_account': {'es': 'Salir de tu cuenta', 'en': 'Sign out of your account'},
    'profile_updated': {'es': 'Perfil actualizado correctamente', 'en': 'Profile updated successfully'},
    'password_updated': {'es': 'Contraseña actualizada correctamente', 'en': 'Password updated successfully'},
    'save_changes': {'es': 'Guardar Cambios', 'en': 'Save Changes'},
    'session_unavailable': {'es': 'Sesión no disponible', 'en': 'Session unavailable'},
    'session_error_message': {'es': 'No se pudo cargar la información del usuario. Por favor, inicia sesión nuevamente.', 'en': 'Could not load user information. Please log in again.'},
    
    // ============================================
    // ALERTAS Y MENSAJES
    // ============================================
    'confirm_delete': {'es': '¿Estás seguro de que deseas eliminar?', 'en': 'Are you sure you want to delete?'},
    'action_irreversible': {'es': 'Esta acción no se puede deshacer', 'en': 'This action cannot be undone'},
    'connection_error': {'es': 'Error de conexión', 'en': 'Connection error'},
    'try_again': {'es': 'Inténtalo de nuevo', 'en': 'Try again'},
    'no_internet': {'es': 'Sin conexión a internet', 'en': 'No internet connection'},
    'something_wrong': {'es': 'Algo salió mal', 'en': 'Something went wrong'},
    'min_characters': {'es': 'Mínimo 6 caracteres', 'en': 'Minimum 6 characters'},
    'passwords_not_match': {'es': 'Las contraseñas no coinciden', 'en': 'Passwords do not match'},
    'invalid_email': {'es': 'Correo electrónico inválido', 'en': 'Invalid email'},
    'field_required': {'es': 'Este campo es requerido', 'en': 'This field is required'},
    'name_required': {'es': 'El nombre es requerido', 'en': 'Name is required'},
    
    // ============================================
    // MÉTODOS DE PAGO
    // ============================================
    'cash': {'es': 'Efectivo', 'en': 'Cash'},
    'credit_card': {'es': 'Tarjeta de Crédito', 'en': 'Credit Card'},
    'debit_card': {'es': 'Tarjeta de Débito', 'en': 'Debit Card'},
    'transfer': {'es': 'Transferencia', 'en': 'Transfer'},
    'other': {'es': 'Otro', 'en': 'Other'},
    
    // ============================================
    // CATEGORÍAS DE GASTOS
    // ============================================
    'general': {'es': 'General', 'en': 'General'},
    'supplies': {'es': 'Suministros', 'en': 'Supplies'},
    'rent': {'es': 'Alquiler', 'en': 'Rent'},
    'utilities': {'es': 'Servicios', 'en': 'Utilities'},
    'salaries': {'es': 'Salarios', 'en': 'Salaries'},
    'marketing': {'es': 'Marketing', 'en': 'Marketing'},
    'maintenance': {'es': 'Mantenimiento', 'en': 'Maintenance'},
    'transport': {'es': 'Transporte', 'en': 'Transport'},
    
    // ============================================
    // TIEMPO
    // ============================================
    'now': {'es': 'Ahora', 'en': 'Now'},
    'ago': {'es': 'hace', 'en': 'ago'},
    'minutes': {'es': 'minutos', 'en': 'minutes'},
    'hours': {'es': 'horas', 'en': 'hours'},
    'days': {'es': 'días', 'en': 'days'},
    'weeks': {'es': 'semanas', 'en': 'weeks'},
    'months': {'es': 'meses', 'en': 'months'},
    
    // ============================================
    // MESES
    // ============================================
    'january': {'es': 'Enero', 'en': 'January'},
    'february': {'es': 'Febrero', 'en': 'February'},
    'march': {'es': 'Marzo', 'en': 'March'},
    'april': {'es': 'Abril', 'en': 'April'},
    'may': {'es': 'Mayo', 'en': 'May'},
    'june': {'es': 'Junio', 'en': 'June'},
    'july': {'es': 'Julio', 'en': 'July'},
    'august': {'es': 'Agosto', 'en': 'August'},
    'september': {'es': 'Septiembre', 'en': 'September'},
    'october': {'es': 'Octubre', 'en': 'October'},
    'november': {'es': 'Noviembre', 'en': 'November'},
    'december': {'es': 'Diciembre', 'en': 'December'},
  };

  /// Obtiene el texto traducido según el idioma
  static String obtener(String clave, String idioma) {
    final traduccion = _textos[clave];
    if (traduccion == null) return clave;
    return traduccion[idioma] ?? traduccion['es'] ?? clave;
  }

  /// Obtiene el texto en español
  static String es(String clave) => obtener(clave, 'es');

  /// Obtiene el texto en inglés
  static String en(String clave) => obtener(clave, 'en');
}
