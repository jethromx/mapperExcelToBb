-- ========================================
-- ESQUEMA SQL SERVER - ERROR_REF_TEL
-- ========================================
-- Generado automáticamente para SQL Server
-- Base de datos para procesar estructura JSON compleja del campo Response

-- ========================================
-- Configuración inicial
-- ========================================
USE master;
GO

-- Crear base de datos si no existe
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'ErrorRefTel')
BEGIN
    CREATE DATABASE ErrorRefTel;
END
GO

USE ErrorRefTel;
GO

-- ========================================
-- Tabla Principal: Participantes
-- ========================================
IF OBJECT_ID('participantes', 'U') IS NULL
BEGIN
    CREATE TABLE participantes (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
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
        created_at DATETIME2 DEFAULT GETDATE(),
        updated_at DATETIME2 DEFAULT GETDATE(),
        CONSTRAINT uk_nss UNIQUE (nss)
    );
END
GO

-- Índices para participantes
CREATE NONCLUSTERED INDEX idx_participantes_curp ON participantes(curp);
CREATE NONCLUSTERED INDEX idx_participantes_apellidos ON participantes(apellido_paterno, apellido_materno);
CREATE NONCLUSTERED INDEX idx_participantes_nombre ON participantes(nombre);
GO

-- Trigger para actualizar updated_at automáticamente
IF OBJECT_ID('tr_participantes_update', 'TR') IS NOT NULL
    DROP TRIGGER tr_participantes_update;
GO

CREATE TRIGGER tr_participantes_update
ON participantes
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE participantes
    SET updated_at = GETDATE()
    FROM participantes p
    INNER JOIN inserted i ON p.id = i.id;
END
GO

-- ========================================
-- Tabla: Afores
-- ========================================
IF OBJECT_ID('afores', 'U') IS NULL
BEGIN
    CREATE TABLE afores (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nss VARCHAR(20) NOT NULL,
        activo VARCHAR(1),
        clave_afore VARCHAR(10),
        descripcion_afore VARCHAR(100),
        telefono_afore VARCHAR(20),
        tipo_administracion VARCHAR(5),
        created_at DATETIME2 DEFAULT GETDATE(),
        CONSTRAINT fk_afores_nss FOREIGN KEY (nss)
            REFERENCES participantes(nss) ON DELETE CASCADE
    );
END
GO

-- Índices para afores
CREATE NONCLUSTERED INDEX idx_afores_nss ON afores(nss);
CREATE NONCLUSTERED INDEX idx_afores_clave ON afores(clave_afore);
GO

-- ========================================
-- Tabla: Domicilios
-- ========================================
IF OBJECT_ID('domicilios', 'U') IS NULL
BEGIN
    CREATE TABLE domicilios (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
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
        created_at DATETIME2 DEFAULT GETDATE(),
        CONSTRAINT fk_domicilios_nss FOREIGN KEY (nss)
            REFERENCES participantes(nss) ON DELETE CASCADE
    );
END
GO

-- Índices para domicilios
CREATE NONCLUSTERED INDEX idx_domicilios_nss ON domicilios(nss);
CREATE NONCLUSTERED INDEX idx_domicilios_cp ON domicilios(codigo_postal);
CREATE NONCLUSTERED INDEX idx_domicilios_ciudad ON domicilios(ciudad);
GO

-- ========================================
-- Tabla: Marcas
-- ========================================
IF OBJECT_ID('marcas', 'U') IS NULL
BEGIN
    CREATE TABLE marcas (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nss VARCHAR(20) NOT NULL,
        clave_proceso VARCHAR(20),
        descripcion_proceso VARCHAR(200),
        created_at DATETIME2 DEFAULT GETDATE(),
        CONSTRAINT fk_marcas_nss FOREIGN KEY (nss)
            REFERENCES participantes(nss) ON DELETE CASCADE
    );
END
GO

-- Índices para marcas
CREATE NONCLUSTERED INDEX idx_marcas_nss ON marcas(nss);
CREATE NONCLUSTERED INDEX idx_marcas_clave ON marcas(clave_proceso);
GO

-- ========================================
-- Tabla: Teléfonos
-- ========================================
IF OBJECT_ID('telefonos', 'U') IS NULL
BEGIN
    CREATE TABLE telefonos (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nss VARCHAR(20) NOT NULL,
        tipo_telefono VARCHAR(20),
        telefono VARCHAR(20),
        created_at DATETIME2 DEFAULT GETDATE(),
        CONSTRAINT fk_telefonos_nss FOREIGN KEY (nss)
            REFERENCES participantes(nss) ON DELETE CASCADE
    );
END
GO

-- Índices para telefonos
CREATE NONCLUSTERED INDEX idx_telefonos_nss ON telefonos(nss);
GO

-- ========================================
-- Vistas útiles
-- ========================================

-- Vista completa de participante con su afore actual
IF OBJECT_ID('v_participantes_afore', 'V') IS NOT NULL
    DROP VIEW v_participantes_afore;
GO

CREATE VIEW v_participantes_afore AS
SELECT
    p.*,
    a.descripcion_afore,
    a.telefono_afore,
    a.tipo_administracion
FROM participantes p
LEFT JOIN afores a ON p.nss = a.nss;
GO

-- Vista de participantes con domicilio
IF OBJECT_ID('v_participantes_domicilio', 'V') IS NOT NULL
    DROP VIEW v_participantes_domicilio;
GO

CREATE VIEW v_participantes_domicilio AS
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
GO

-- Vista de participantes con marcas
IF OBJECT_ID('v_participantes_marcas', 'V') IS NOT NULL
    DROP VIEW v_participantes_marcas;
GO

CREATE VIEW v_participantes_marcas AS
SELECT
    p.nss,
    p.curp,
    CONCAT(p.nombre, ' ', p.apellido_paterno, ' ', p.apellido_materno) as nombre_completo,
    STRING_AGG(m.descripcion_proceso, ', ') WITHIN GROUP (ORDER BY m.id) as marcas
FROM participantes p
LEFT JOIN marcas m ON p.nss = m.nss
GROUP BY p.nss, p.curp, p.nombre, p.apellido_paterno, p.apellido_materno;
GO

-- ========================================
-- Propiedades extendidas (Documentación)
-- ========================================

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Tabla principal con información de participantes del sistema de AFORE',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'participantes';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Información de AFORE asociada a cada participante',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'afores';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Direcciones de los participantes (puede haber múltiples)',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'domicilios';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Marcas o procesos asociados a los participantes',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'marcas';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Teléfonos de contacto de los participantes',
    @level0type = N'SCHEMA', @level0name = 'dbo',
    @level1type = N'TABLE', @level1name = 'telefonos';
GO

-- ========================================
-- Stored Procedures útiles
-- ========================================

-- SP para obtener información completa de un participante
IF OBJECT_ID('sp_GetParticipanteCompleto', 'P') IS NOT NULL
    DROP PROCEDURE sp_GetParticipanteCompleto;
GO

CREATE PROCEDURE sp_GetParticipanteCompleto
    @nss VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    -- Datos del participante
    SELECT * FROM participantes WHERE nss = @nss;

    -- Afore
    SELECT * FROM afores WHERE nss = @nss;

    -- Domicilios
    SELECT * FROM domicilios WHERE nss = @nss;

    -- Marcas
    SELECT * FROM marcas WHERE nss = @nss;

    -- Teléfonos
    SELECT * FROM telefonos WHERE nss = @nss;
END
GO

-- SP para buscar participantes
IF OBJECT_ID('sp_BuscarParticipantes', 'P') IS NOT NULL
    DROP PROCEDURE sp_BuscarParticipantes;
GO

CREATE PROCEDURE sp_BuscarParticipantes
    @criterio VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.*,
        a.descripcion_afore
    FROM participantes p
    LEFT JOIN afores a ON p.nss = a.nss
    WHERE
        p.nss LIKE '%' + @criterio + '%'
        OR p.curp LIKE '%' + @criterio + '%'
        OR p.nombre LIKE '%' + @criterio + '%'
        OR p.apellido_paterno LIKE '%' + @criterio + '%'
        OR p.apellido_materno LIKE '%' + @criterio + '%';
END
GO

-- ========================================
-- Funciones útiles
-- ========================================

-- Función para obtener nombre completo
IF OBJECT_ID('fn_GetNombreCompleto', 'FN') IS NOT NULL
    DROP FUNCTION fn_GetNombreCompleto;
GO

CREATE FUNCTION fn_GetNombreCompleto
(
    @nss VARCHAR(20)
)
RETURNS VARCHAR(200)
AS
BEGIN
    DECLARE @nombreCompleto VARCHAR(200);

    SELECT @nombreCompleto = CONCAT(nombre, ' ', apellido_paterno, ' ', apellido_materno)
    FROM participantes
    WHERE nss = @nss;

    RETURN @nombreCompleto;
END
GO

-- ========================================
-- Seguridad y Permisos
-- ========================================

-- Ejemplo: Crear login y usuario de solo lectura
-- CREATE LOGIN error_ref_tel_readonly WITH PASSWORD = 'Password123!';
-- CREATE USER error_ref_tel_readonly FOR LOGIN error_ref_tel_readonly;
-- GRANT SELECT ON SCHEMA::dbo TO error_ref_tel_readonly;

-- Ejemplo: Crear login y usuario de lectura/escritura
-- CREATE LOGIN error_ref_tel_readwrite WITH PASSWORD = 'Password123!';
-- CREATE USER error_ref_tel_readwrite FOR LOGIN error_ref_tel_readwrite;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO error_ref_tel_readwrite;

-- ========================================
-- Configuración de Base de Datos
-- ========================================

-- Configurar nivel de compatibilidad
ALTER DATABASE ErrorRefTel SET COMPATIBILITY_LEVEL = 150; -- SQL Server 2019
GO

-- Habilitar cambios de esquema en las tablas
ALTER DATABASE ErrorRefTel SET ALLOW_SNAPSHOT_ISOLATION ON;
GO

ALTER DATABASE ErrorRefTel SET READ_COMMITTED_SNAPSHOT ON;
GO

-- ========================================
-- Estadísticas y Mantenimiento
-- ========================================

-- Crear índices de estadísticas
CREATE STATISTICS stat_participantes_nombre ON participantes(nombre);
CREATE STATISTICS stat_participantes_curp ON participantes(curp);
GO

-- ========================================
-- Script completado
-- ========================================
-- Para ejecutar:
-- sqlcmd -S servidor -d ErrorRefTel -i schema_error_ref_tel_sqlserver.sql
-- O desde SQL Server Management Studio (SSMS)

PRINT 'Esquema ErrorRefTel creado exitosamente para SQL Server';
GO
