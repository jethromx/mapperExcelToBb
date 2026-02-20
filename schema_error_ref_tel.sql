-- Esquema de base de datos para ERROR_REF_TEL
-- Generado automáticamente para soportar la estructura JSON compleja del campo Response

-- ========================================
-- Tabla Principal: Participantes
-- ========================================
CREATE TABLE IF NOT EXISTS participantes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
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
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_nss (nss),
    KEY idx_curp (curp),
    KEY idx_apellidos (apellido_paterno, apellido_materno)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Tabla: Afores
-- ========================================
CREATE TABLE IF NOT EXISTS afores (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    activo VARCHAR(1),
    clave_afore VARCHAR(10),
    descripcion_afore VARCHAR(100),
    telefono_afore VARCHAR(20),
    tipo_administracion VARCHAR(5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    KEY idx_nss (nss),
    KEY idx_clave_afore (clave_afore),
    FOREIGN KEY (nss) REFERENCES participantes(nss) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Tabla: Domicilios
-- ========================================
CREATE TABLE IF NOT EXISTS domicilios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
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
    KEY idx_nss (nss),
    KEY idx_codigo_postal (codigo_postal),
    FOREIGN KEY (nss) REFERENCES participantes(nss) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Tabla: Marcas
-- ========================================
CREATE TABLE IF NOT EXISTS marcas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    clave_proceso VARCHAR(20),
    descripcion_proceso VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    KEY idx_nss (nss),
    KEY idx_clave_proceso (clave_proceso),
    FOREIGN KEY (nss) REFERENCES participantes(nss) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Tabla: Teléfonos
-- ========================================
CREATE TABLE IF NOT EXISTS telefonos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nss VARCHAR(20) NOT NULL,
    tipo_telefono VARCHAR(20),
    telefono VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    KEY idx_nss (nss),
    FOREIGN KEY (nss) REFERENCES participantes(nss) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
    GROUP_CONCAT(m.descripcion_proceso SEPARATOR ', ') as marcas
FROM participantes p
LEFT JOIN marcas m ON p.nss = m.nss
GROUP BY p.nss, p.curp, p.nombre, p.apellido_paterno, p.apellido_materno;
