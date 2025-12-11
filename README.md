# MarketMove S.L - Plataforma de Gestión Empresarial

MarketMove S.L es una solución de gestión empresarial diseñada para pequeñas y medianas empresas que necesitan controlar ventas, gastos, inventario y resultados en tiempo real desde cualquier dispositivo.

El sistema está desarrollado con Flutter y utiliza Supabase (PostgreSQL en la nube) como backend, lo que ofrece una base tecnológica moderna, escalable y segura, preparada para acompañar el crecimiento del negocio del cliente.

![MarketMove S.L](assets/images/logo.png)

## 🚀 Características

### Autenticación
- ✅ Registro con email, contraseña y teléfono
- ✅ Inicio de sesión con Google
- ✅ Recuperación de contraseña
- ✅ Sistema de roles (Superadmin, Dueño, Empleado)

### Gestión de Ventas
- ✅ Registro de ventas con carrito
- ✅ Múltiples métodos de pago
- ✅ Historial de ventas
- ✅ Estadísticas diarias y mensuales

### Gestión de Gastos
- ✅ Registro de gastos con foto adjunta
- ✅ Categorización de gastos
- ✅ Historial con filtros

### Catálogo de Productos
- ✅ Gestión completa de productos
- ✅ Categorías personalizables
- ✅ Control de stock
- ✅ Alertas de stock bajo
- ✅ Código de barras (opcional)

### Dashboard
- ✅ Ganancias del día
- ✅ Ventas totales
- ✅ Gastos totales
- ✅ Comparativa mensual
- ✅ Gráficos interactivos
- ✅ Alertas de stock bajo

### Reportes
- ✅ Exportación a Excel
- ✅ Envío de informes por email
- ✅ Filtros por fecha

### Configuración
- ✅ Tema claro/oscuro
- ✅ Soporte multiidioma (Español/Inglés)
- ✅ Gestión de usuarios (admin)

## 📱 Plataformas

- Android
- iOS

## 🛠️ Tecnologías

- **Framework**: Flutter 3.x
- **Backend**: Supabase
- **Base de datos**: PostgreSQL (tiempo real)
- **Estado**: Provider
- **Navegación**: GoRouter
- **Gráficos**: FL Chart
- **UI**: Material Design 3

## 📦 Instalación

### Prerrequisitos

- Flutter SDK 3.0+
- Dart 3.0+
- Cuenta en Supabase

### Pasos

1. Clonar el repositorio:
```bash
git clone <repository-url>
cd crm_flutter
```

2. Instalar dependencias:
```bash
flutter pub get
```

3. Configurar Supabase:
   - Crear proyecto en [Supabase](https://supabase.com)
   - Ejecutar el archivo `database/schema.sql` en el SQL Editor
   - Actualizar las credenciales en `lib/configuracion/constantes.dart`

4. Ejecutar la aplicación:
```bash
flutter run
```

## 🗄️ Base de Datos

El esquema completo de la base de datos se encuentra en:
```
database/schema.sql
```

### Tablas principales:
- `usuarios` - Usuarios del sistema
- `roles` - Roles y permisos
- `productos` - Catálogo de productos
- `categorias` - Categorías de productos
- `ventas` - Registro de ventas
- `detalle_ventas` - Productos de cada venta
- `gastos` - Registro de gastos
- `metodos_pago` - Métodos de pago
- `alertas` - Notificaciones del sistema

## 🔐 Roles y Permisos

| Permiso | Superadmin | Dueño | Empleado |
|---------|:----------:|:-----:|:--------:|
| Crear | ✅ | ✅ | ✅ |
| Leer | ✅ | ✅ | ✅ |
| Actualizar | ✅ | ✅ | ❌ |
| Eliminar | ✅ | ✅ | ❌ |
| Gestionar usuarios | ✅ | ❌ | ❌ |
| Exportar | ✅ | ✅ | ❌ |
| Configurar | ✅ | ✅ | ❌ |

## 📂 Estructura del Proyecto

```
lib/
├── main.dart                    # Punto de entrada
├── configuracion/
│   ├── constantes.dart          # Constantes globales
│   ├── tema.dart                # Configuración de temas
│   └── rutas.dart               # Rutas de navegación
├── modelos/
│   ├── usuario.dart
│   ├── producto.dart
│   ├── venta.dart
│   ├── gasto.dart
│   └── ...
├── servicios/
│   ├── servicio_autenticacion.dart
│   ├── servicio_productos.dart
│   ├── servicio_ventas.dart
│   ├── servicio_gastos.dart
│   └── ...
├── proveedores/
│   ├── proveedor_tema.dart
│   └── proveedor_idioma.dart
├── pantallas/
│   ├── autenticacion/
│   ├── dashboard/
│   ├── ventas/
│   ├── gastos/
│   ├── productos/
│   ├── usuarios/
│   ├── reportes/
│   └── configuracion/
├── componentes/
│   ├── boton_primario.dart
│   ├── campo_texto_personalizado.dart
│   ├── tarjeta_metrica.dart
│   └── ...
└── utilidades/
    ├── exportar_excel.dart
    └── enviar_email.dart
```

## 🎨 Diseño

La aplicación utiliza un diseño moderno con:
- Material Design 3
- Gradientes y sombras suaves
- Animaciones fluidas
- Modo claro y oscuro
- Colores personalizables

### Paleta de colores principal:
- Primario: `#6366F1` (Indigo)
- Secundario: `#14B8A6` (Teal)
- Éxito: `#10B981` (Emerald)
- Error: `#EF4444` (Red)
- Advertencia: `#F59E0B` (Amber)

## 🌐 Internacionalización

La aplicación soporta:
- 🇪🇸 Español (por defecto)
- 🇺🇸 English

## 📧 Contacto

Para soporte o consultas, contactar al desarrollador.

## 📄 Licencia

Este proyecto es privado y su uso está restringido al cliente autorizado.

---

**MarketMove S.L** - Gestión empresarial inteligente
