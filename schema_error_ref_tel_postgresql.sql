-- ========================================
-- ESQUEMA POSTGRESQL - ERROR_REF_TEL
-- ========================================
-- Generado automáticamente para PostgreSQL
-- Base de datos para procesar estructura JSON compleja del campo Response

-- ========================================
-- Tabla Principal: Participantes
-- ========================================
CREATE TABLE IF NOT EXISTS participantes (
    id BIGSERIAL PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    curp VARCHAR(18) NOT NULL,
    apellido_paterno VARCHAR(50),
    apellido_materno VARCHAR(50),
    nombre VARCHAR(100),
    tipo_afiliacion VARCHAR(5),
    fecha_aut_traspaso VARCHAR(20),
    fecha_inicio_afore VARCHAR(20),
    fecha_nacimiento VARCHAR(20),
    sexo VARCHAR(1),
    documento_probatorio VARCHAR(50),
    folio_doc_probatorio VARCHAR(50),
    curp_raiz VARCHAR(18),
    clave_giro VARCHAR(10),
    grado_estudios VARCHAR(10),
    ocupacion VARCHAR(10),
    tipo_admin VARCHAR(10),
    fecha_primera_afiliacion VARCHAR(20),
    nacionalidad VARCHAR(5),
    entidad_nacimiento VARCHAR(10),
    salario_diario_integrado DECIMAL(10,2),
    periodo_pago VARCHAR(10),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_nss UNIQUE (nss)
);

-- Índices para participantes
CREATE INDEX IF NOT EXISTS idx_participantes_curp ON participantes(curp);
CREATE INDEX IF NOT EXISTS idx_participantes_apellidos ON participantes(apellido_paterno, apellido_materno);
CREATE INDEX IF NOT EXISTS idx_participantes_nombre ON participantes(nombre);

-- Función y trigger para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_participantes_updated_at BEFORE UPDATE
    ON participantes FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Tabla: Afores
-- ========================================
CREATE TABLE IF NOT EXISTS afores (
    id BIGSERIAL PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    activo VARCHAR(1),
    clave_afore VARCHAR(10),
    descripcion_afore VARCHAR(100),
    telefono_afore VARCHAR(20),
    tipo_administracion VARCHAR(5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_afores_nss FOREIGN KEY (nss)
        REFERENCES participantes(nss) ON DELETE CASCADE
);

-- Índices para afores
CREATE INDEX IF NOT EXISTS idx_afores_nss ON afores(nss);
CREATE INDEX IF NOT EXISTS idx_afores_clave ON afores(clave_afore);

-- ========================================
-- Tabla: Domicilios
-- ========================================
CREATE TABLE IF NOT EXISTS domicilios (
    id BIGSERIAL PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    calle VARCHAR(100),
    ciudad VARCHAR(100),
    codigo_postal VARCHAR(10),
    colonia VARCHAR(100),
    numero_exterior VARCHAR(20),
    numero_interior VARCHAR(20),
    fecha_actualiza VARCHAR(20),
    municipio VARCHAR(100),
    clave_municipio VARCHAR(10),
    tipo_domicilio VARCHAR(5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_domicilios_nss FOREIGN KEY (nss)
        REFERENCES participantes(nss) ON DELETE CASCADE
);

-- Índices para domicilios
CREATE INDEX IF NOT EXISTS idx_domicilios_nss ON domicilios(nss);
CREATE INDEX IF NOT EXISTS idx_domicilios_cp ON domicilios(codigo_postal);
CREATE INDEX IF NOT EXISTS idx_domicilios_ciudad ON domicilios(ciudad);

-- ========================================
-- Tabla: Marcas
-- ========================================
CREATE TABLE IF NOT EXISTS marcas (
    id BIGSERIAL PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    clave_proceso VARCHAR(20),
    descripcion_proceso VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_marcas_nss FOREIGN KEY (nss)
        REFERENCES participantes(nss) ON DELETE CASCADE
);

-- Índices para marcas
CREATE INDEX IF NOT EXISTS idx_marcas_nss ON marcas(nss);
CREATE INDEX IF NOT EXISTS idx_marcas_clave ON marcas(clave_proceso);

-- ========================================
-- Tabla: Teléfonos
-- ========================================
CREATE TABLE IF NOT EXISTS telefonos (
    id BIGSERIAL PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    tipo_telefono VARCHAR(20),
    telefono VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_telefonos_nss FOREIGN KEY (nss)
        REFERENCES participantes(nss) ON DELETE CASCADE
);

-- Índices para telefonos
CREATE INDEX IF NOT EXISTS idx_telefonos_nss ON telefonos(nss);

-- ========================================
-- Vistas útiles
-- ========================================

-- Vista completa de participante con su afore actual
CREATE OR REPLACE VIEW v_participantes_afore AS
SELECT
    p.*,
    a.descripcion_afore,
    a.telefono_afore,
    a.tipo_administracion
FROM participantes p
LEFT JOIN afores a ON p.nss = a.nss;

-- Vista de participantes con domicilio
CREATE OR REPLACE VIEW v_participantes_domicilio AS
SELECT
    p.nss,
    p.curp,
    CONCAT(p.nombre, ' ', p.apellido_paterno, ' ', p.apellido_materno) as nombre_completo,
    d.calle,
    d.numero_exterior,
    d.colonia,
    d.codigo_postal,
    d.ciudad,
    d.municipio
FROM participantes p
LEFT JOIN domicilios d ON p.nss = d.nss;

-- Vista de participantes con marcas
CREATE OR REPLACE VIEW v_participantes_marcas AS
SELECT
    p.nss,
    p.curp,
    CONCAT(p.nombre, ' ', p.apellido_paterno, ' ', p.apellido_materno) as nombre_completo,
    STRING_AGG(m.descripcion_proceso, ', ') as marcas
FROM participantes p
LEFT JOIN marcas m ON p.nss = m.nss
GROUP BY p.nss, p.curp, p.nombre, p.apellido_paterno, p.apellido_materno;

-- ========================================
-- Comentarios en las tablas (Documentación)
-- ========================================

COMMENT ON TABLE participantes IS 'Tabla principal con información de participantes del sistema de AFORE';
COMMENT ON TABLE afores IS 'Información de AFORE asociada a cada participante';
COMMENT ON TABLE domicilios IS 'Direcciones de los participantes (puede haber múltiples)';
COMMENT ON TABLE marcas IS 'Marcas o procesos asociados a los participantes';
COMMENT ON TABLE telefonos IS 'Teléfonos de contacto de los participantes';

COMMENT ON COLUMN participantes.nss IS 'Número de Seguridad Social (clave única)';
COMMENT ON COLUMN participantes.curp IS 'Clave Única de Registro de Población';
COMMENT ON COLUMN participantes.salario_diario_integrado IS 'Salario diario integrado del participante';

-- ========================================
-- Permisos (ajustar según necesidades)
-- ========================================

-- Ejemplo: Crear rol de solo lectura
-- CREATE ROLE error_ref_tel_readonly;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO error_ref_tel_readonly;
-- GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO error_ref_tel_readonly;

-- Ejemplo: Crear rol de lectura/escritura
-- CREATE ROLE error_ref_tel_readwrite;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO error_ref_tel_readwrite;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO error_ref_tel_readwrite;

-- ========================================
-- Script completado
-- ========================================
-- Para ejecutar:
-- psql -U usuario -d database -f schema_error_ref_tel_postgresql.sql
