// Archivo principal de la aplicación CRM Flutter
// Punto de entrada y configuración inicial

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'configuracion/constantes.dart';
import 'configuracion/tema.dart';
import 'configuracion/rutas.dart';
import 'servicios/servicio_autenticacion.dart';
import 'servicios/servicio_productos.dart';
import 'servicios/servicio_ventas.dart';
import 'servicios/servicio_gastos.dart';
import 'servicios/servicio_usuarios.dart';
import 'servicios/servicio_categorias.dart';
import 'servicios/servicio_alertas.dart';
import 'proveedores/proveedor_tema.dart';
import 'proveedores/proveedor_idioma.dart';

/// Función principal - punto de entrada de la aplicación
void main() async {
  // Asegurar inicialización de Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientación preferida
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Configurar estilo de la barra de estado para modo oscuro
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,  // Iconos claros para fondo oscuro
      statusBarBrightness: Brightness.dark,       // Para iOS
      systemNavigationBarColor: Color(0xFF0D0D0F), // Color de fondo oscuro
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Inicializar Supabase
  await Supabase.initialize(
    url: Constantes.supabaseUrl,
    anonKey: Constantes.supabaseAnonKey,
  );

  // Ejecutar la aplicación
  runApp(const CRMApp());
}

/// Widget principal de la aplicación
class CRMApp extends StatelessWidget {
  const CRMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Proveedores de estado global
      providers: [
        // Proveedor de tema (claro/oscuro)
        ChangeNotifierProvider(create: (_) => ProveedorTema()),
        
        // Proveedor de idioma (español/inglés)
        ChangeNotifierProvider(create: (_) => ProveedorIdioma()),
        
        // Servicio de autenticación
        ChangeNotifierProvider(create: (_) => ServicioAutenticacion()),
        
        // Servicio de productos
        ChangeNotifierProvider(create: (_) => ServicioProductos()),
        
        // Servicio de ventas
        ChangeNotifierProvider(create: (_) => ServicioVentas()),
        
        // Servicio de gastos
        ChangeNotifierProvider(create: (_) => ServicioGastos()),
        
        // Servicio de usuarios
        ChangeNotifierProvider(create: (_) => ServicioUsuarios()),
        
        // Servicio de categorías
        ChangeNotifierProvider(create: (_) => ServicioCategorias()),
        
        // Servicio de alertas
        ChangeNotifierProvider(create: (_) => ServicioAlertas()),
      ],
      child: Consumer2<ProveedorTema, ProveedorIdioma>(
        builder: (context, proveedorTema, proveedorIdioma, child) {
          return MaterialApp.router(
            // Configuración básica
            title: 'MarketMove S.L',
            debugShowCheckedModeBanner: false,
            
            // Tema de la aplicación
            theme: TemaApp.temaClaro,
            darkTheme: TemaApp.temaOscuro,
            themeMode: proveedorTema.modoTema,
            
            // Configuración de rutas
            routerConfig: rutasApp,
            
            // Localización
            locale: proveedorIdioma.idiomaActual,
            supportedLocales: const [
              Locale('es', 'ES'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          );
        },
      ),
    );
  }
}
