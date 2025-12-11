-- ============================================
-- CRM FLUTTER - ESQUEMA DE BASE DE DATOS
-- Base de datos: Supabase (PostgreSQL)
-- ============================================

-- Habilitar extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- TABLA: roles
-- Define los roles del sistema
-- ============================================
CREATE TABLE IF NOT EXISTS roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    permisos JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar roles por defecto
INSERT INTO roles (nombre, descripcion, permisos) VALUES
('superadmin', 'Administrador con todos los permisos', '{"crear": true, "leer": true, "actualizar": true, "eliminar": true, "gestionar_usuarios": true, "exportar": true, "configurar": true}'),
('dueno', 'Dueño del negocio con permisos amplios', '{"crear": true, "leer": true, "actualizar": true, "eliminar": true, "gestionar_usuarios": false, "exportar": true, "configurar": true}'),
('empleado', 'Empleado con permisos limitados', '{"crear": true, "leer": true, "actualizar": false, "eliminar": false, "gestionar_usuarios": false, "exportar": false, "configurar": false}')
ON CONFLICT (nombre) DO NOTHING;

-- ============================================
-- TABLA: usuarios
-- Almacena información de usuarios del CRM
-- ============================================
CREATE TABLE IF NOT EXISTS usuarios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100),
    telefono VARCHAR(20),
    foto_url TEXT,
    rol_id UUID REFERENCES roles(id),
    activo BOOLEAN DEFAULT TRUE,
    ultimo_acceso TIMESTAMP WITH TIME ZONE,
    idioma VARCHAR(10) DEFAULT 'es',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Asegurar que auth_id se rellene por defecto con el usuario autenticado
ALTER TABLE usuarios
    ALTER COLUMN auth_id SET DEFAULT auth.uid();

-- ============================================
-- TABLA: categorias
-- Categorías de productos
-- ============================================
CREATE TABLE IF NOT EXISTS categorias (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    color VARCHAR(7) DEFAULT '#6366F1',
    icono VARCHAR(50) DEFAULT 'category',
    activa BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar categorías por defecto
INSERT INTO categorias (nombre, descripcion, color) VALUES
('General', 'Productos generales', '#6366F1'),
('Electrónica', 'Dispositivos electrónicos', '#EC4899'),
('Ropa', 'Prendas de vestir', '#14B8A6'),
('Alimentos', 'Productos alimenticios', '#F59E0B'),
('Servicios', 'Servicios ofrecidos', '#8B5CF6')
ON CONFLICT DO NOTHING;

-- ============================================
-- TABLA: productos
-- Catálogo de productos
-- ============================================
CREATE TABLE IF NOT EXISTS productos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(12, 2) NOT NULL DEFAULT 0,
    costo DECIMAL(12, 2) DEFAULT 0,
    stock INTEGER DEFAULT 0,
    stock_minimo INTEGER DEFAULT 5,
    codigo_barras VARCHAR(100),
    categoria_id UUID REFERENCES categorias(id),
    imagen_url TEXT,
    activo BOOLEAN DEFAULT TRUE,
    created_by UUID REFERENCES usuarios(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para búsqueda por código de barras
CREATE INDEX IF NOT EXISTS idx_productos_codigo_barras ON productos(codigo_barras);
CREATE INDEX IF NOT EXISTS idx_productos_categoria ON productos(categoria_id);

-- ============================================
-- TABLA: metodos_pago
-- Métodos de pago disponibles
-- ============================================
CREATE TABLE IF NOT EXISTS metodos_pago (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(50) NOT NULL UNIQUE,
    icono VARCHAR(50) DEFAULT 'payment',
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar métodos de pago por defecto
INSERT INTO metodos_pago (nombre, icono) VALUES
('Efectivo', 'money'),
('Tarjeta de Crédito', 'credit_card'),
('Tarjeta de Débito', 'credit_card'),
('Transferencia', 'account_balance'),
('PayPal', 'paypal'),
('Otro', 'more_horiz')
ON CONFLICT (nombre) DO NOTHING;

-- ============================================
-- TABLA: ventas
-- Registro de ventas
-- ============================================
CREATE TABLE IF NOT EXISTS ventas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_venta VARCHAR(50) UNIQUE,
    fecha TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    subtotal DECIMAL(12, 2) DEFAULT 0,
    impuestos DECIMAL(12, 2) DEFAULT 0,
    descuento DECIMAL(12, 2) DEFAULT 0,
    total DECIMAL(12, 2) NOT NULL,
    metodo_pago_id UUID REFERENCES metodos_pago(id),
    comentarios TEXT,
    estado VARCHAR(20) DEFAULT 'completada',
    usuario_id UUID REFERENCES usuarios(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para ventas
CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON ventas(fecha);
CREATE INDEX IF NOT EXISTS idx_ventas_usuario ON ventas(usuario_id);

-- ============================================
-- TABLA: detalle_ventas
-- Detalle de productos vendidos
-- ============================================
CREATE TABLE IF NOT EXISTS detalle_ventas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    venta_id UUID REFERENCES ventas(id) ON DELETE CASCADE,
    producto_id UUID REFERENCES productos(id),
    cantidad INTEGER NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(12, 2) NOT NULL,
    descuento DECIMAL(12, 2) DEFAULT 0,
    subtotal DECIMAL(12, 2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para detalle de ventas
CREATE INDEX IF NOT EXISTS idx_detalle_ventas_venta ON detalle_ventas(venta_id);

-- ============================================
-- TABLA: gastos
-- Registro de gastos
-- ============================================
CREATE TABLE IF NOT EXISTS gastos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_gasto VARCHAR(50) UNIQUE,
    fecha TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    importe DECIMAL(12, 2) NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    cantidad INTEGER DEFAULT 1,
    metodo_pago_id UUID REFERENCES metodos_pago(id),
    categoria VARCHAR(100),
    comentarios TEXT,
    foto_url TEXT,
    usuario_id UUID REFERENCES usuarios(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para gastos
CREATE INDEX IF NOT EXISTS idx_gastos_fecha ON gastos(fecha);
CREATE INDEX IF NOT EXISTS idx_gastos_usuario ON gastos(usuario_id);

-- ============================================
-- TABLA: alertas
-- Sistema de alertas y notificaciones
-- ============================================
CREATE TABLE IF NOT EXISTS alertas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tipo VARCHAR(50) NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    mensaje TEXT,
    leida BOOLEAN DEFAULT FALSE,
    usuario_id UUID REFERENCES usuarios(id),
    referencia_tipo VARCHAR(50),
    referencia_id UUID,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para alertas
CREATE INDEX IF NOT EXISTS idx_alertas_usuario ON alertas(usuario_id);

-- ============================================
-- TABLA: configuracion
-- Configuración general del sistema
-- ============================================
CREATE TABLE IF NOT EXISTS configuracion (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clave VARCHAR(100) NOT NULL UNIQUE,
    valor TEXT,
    tipo VARCHAR(50) DEFAULT 'string',
    descripcion TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar configuración por defecto
INSERT INTO configuracion (clave, valor, tipo, descripcion) VALUES
('nombre_empresa', 'Mi Empresa CRM', 'string', 'Nombre de la empresa'),
('moneda', 'EUR', 'string', 'Moneda del sistema'),
('simbolo_moneda', '€', 'string', 'Símbolo de la moneda'),
('impuesto_default', '21', 'number', 'Porcentaje de impuesto por defecto'),
('stock_minimo_alerta', '5', 'number', 'Stock mínimo para generar alerta'),
('tema', 'light', 'string', 'Tema de la aplicación')
ON CONFLICT (clave) DO NOTHING;

-- ============================================
-- FUNCIONES Y TRIGGERS
-- ============================================

-- Función para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION actualizar_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para updated_at
CREATE TRIGGER trigger_usuarios_updated_at
    BEFORE UPDATE ON usuarios
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

CREATE TRIGGER trigger_productos_updated_at
    BEFORE UPDATE ON productos
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

CREATE TRIGGER trigger_ventas_updated_at
    BEFORE UPDATE ON ventas
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

CREATE TRIGGER trigger_gastos_updated_at
    BEFORE UPDATE ON gastos
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

-- Función para generar número de venta automático
CREATE OR REPLACE FUNCTION generar_numero_venta()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numero_venta = 'VTA-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(CAST((SELECT COUNT(*) + 1 FROM ventas WHERE DATE(fecha) = DATE(NOW())) AS TEXT), 4, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_numero_venta
    BEFORE INSERT ON ventas
    FOR EACH ROW
    WHEN (NEW.numero_venta IS NULL)
    EXECUTE FUNCTION generar_numero_venta();

-- Función para generar número de gasto automático
CREATE OR REPLACE FUNCTION generar_numero_gasto()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numero_gasto = 'GAS-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(CAST((SELECT COUNT(*) + 1 FROM gastos WHERE DATE(fecha) = DATE(NOW())) AS TEXT), 4, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_numero_gasto
    BEFORE INSERT ON gastos
    FOR EACH ROW
    WHEN (NEW.numero_gasto IS NULL)
    EXECUTE FUNCTION generar_numero_gasto();

-- Función para actualizar stock después de una venta
CREATE OR REPLACE FUNCTION actualizar_stock_venta()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE productos 
    SET stock = stock - NEW.cantidad,
        updated_at = NOW()
    WHERE id = NEW.producto_id;
    
    -- Generar alerta si el stock es bajo
    INSERT INTO alertas (tipo, titulo, mensaje, referencia_tipo, referencia_id)
    SELECT 'stock_bajo', 
           'Stock bajo: ' || p.nombre,
           'El producto ' || p.nombre || ' tiene solo ' || p.stock || ' unidades en stock.',
           'producto',
           p.id
    FROM productos p
    WHERE p.id = NEW.producto_id 
      AND p.stock <= p.stock_minimo
      AND p.stock >= 0;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_actualizar_stock_venta
    AFTER INSERT ON detalle_ventas
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_stock_venta();

-- ============================================
-- POLÍTICAS DE SEGURIDAD (RLS)
-- ============================================

-- Habilitar RLS en todas las tablas
ALTER TABLE usuarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE ventas ENABLE ROW LEVEL SECURITY;
ALTER TABLE detalle_ventas ENABLE ROW LEVEL SECURITY;
ALTER TABLE gastos ENABLE ROW LEVEL SECURITY;
ALTER TABLE categorias ENABLE ROW LEVEL SECURITY;
ALTER TABLE alertas ENABLE ROW LEVEL SECURITY;

-- Políticas para usuarios autenticados
CREATE POLICY "Usuarios pueden ver todos los usuarios" ON usuarios
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Usuarios pueden actualizar su propio perfil" ON usuarios
    FOR UPDATE USING (auth.uid() = auth_id);

CREATE POLICY "Usuarios pueden registrarse" ON usuarios
    FOR INSERT WITH CHECK (true);

-- Políticas para productos
CREATE POLICY "Todos pueden ver productos" ON productos
    FOR SELECT USING (true);

CREATE POLICY "Usuarios autenticados pueden gestionar productos" ON productos
    FOR ALL USING (auth.role() = 'authenticated');

-- Políticas para ventas
CREATE POLICY "Usuarios autenticados pueden ver ventas" ON ventas
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Usuarios autenticados pueden crear ventas" ON ventas
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Políticas para detalle_ventas
CREATE POLICY "Usuarios autenticados pueden ver detalle ventas" ON detalle_ventas
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Usuarios autenticados pueden crear detalle ventas" ON detalle_ventas
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Políticas para gastos
CREATE POLICY "Usuarios autenticados pueden ver gastos" ON gastos
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Usuarios autenticados pueden gestionar gastos" ON gastos
    FOR ALL USING (auth.role() = 'authenticated');

-- Políticas para categorías
CREATE POLICY "Todos pueden ver categorías" ON categorias
    FOR SELECT USING (true);

CREATE POLICY "Usuarios autenticados pueden gestionar categorías" ON categorias
    FOR ALL USING (auth.role() = 'authenticated');

-- Políticas para alertas
CREATE POLICY "Usuarios pueden ver sus alertas" ON alertas
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Sistema puede crear alertas" ON alertas
    FOR INSERT WITH CHECK (true);

-- ============================================
-- VISTAS ÚTILES
-- ============================================

-- Vista de resumen de ventas por día
CREATE OR REPLACE VIEW vista_ventas_diarias AS
SELECT 
    DATE(fecha) as fecha,
    COUNT(*) as total_ventas,
    SUM(total) as monto_total,
    AVG(total) as promedio_venta
FROM ventas
WHERE estado = 'completada'
GROUP BY DATE(fecha)
ORDER BY fecha DESC;

-- Vista de resumen de gastos por día
CREATE OR REPLACE VIEW vista_gastos_diarios AS
SELECT 
    DATE(fecha) as fecha,
    COUNT(*) as total_gastos,
    SUM(importe) as monto_total
FROM gastos
GROUP BY DATE(fecha)
ORDER BY fecha DESC;

-- Vista de productos con stock bajo
CREATE OR REPLACE VIEW vista_productos_stock_bajo AS
SELECT 
    p.id,
    p.nombre,
    p.stock,
    p.stock_minimo,
    c.nombre as categoria
FROM productos p
LEFT JOIN categorias c ON p.categoria_id = c.id
WHERE p.stock <= p.stock_minimo AND p.activo = true
ORDER BY p.stock ASC;

-- Vista de resumen mensual
CREATE OR REPLACE VIEW vista_resumen_mensual AS
WITH ventas_mensuales AS (
    SELECT
        TO_CHAR(fecha, 'YYYY-MM') AS mes,
        COUNT(DISTINCT id) AS total_ventas,
        COALESCE(SUM(total), 0) AS ingresos
    FROM ventas
    WHERE estado = 'completada'
    GROUP BY TO_CHAR(fecha, 'YYYY-MM')
),
gastos_mensuales AS (
    SELECT
        TO_CHAR(fecha, 'YYYY-MM') AS mes,
        COALESCE(SUM(importe), 0) AS gastos
    FROM gastos
    GROUP BY TO_CHAR(fecha, 'YYYY-MM')
)
SELECT
    v.mes,
    v.total_ventas,
    v.ingresos,
    COALESCE(g.gastos, 0) AS gastos,
    v.ingresos - COALESCE(g.gastos, 0) AS ganancia_neta
FROM ventas_mensuales v
LEFT JOIN gastos_mensuales g ON g.mes = v.mes
ORDER BY v.mes DESC;

-- ============================================
-- ÍNDICES ADICIONALES PARA RENDIMIENTO
-- ============================================
CREATE INDEX IF NOT EXISTS idx_ventas_estado ON ventas(estado);
CREATE INDEX IF NOT EXISTS idx_productos_activo ON productos(activo);
CREATE INDEX IF NOT EXISTS idx_usuarios_activo ON usuarios(activo);
CREATE INDEX IF NOT EXISTS idx_alertas_leida ON alertas(leida);

-- ============================================
-- FIN DEL ESQUEMA
-- ============================================
