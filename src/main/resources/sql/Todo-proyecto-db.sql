/*
===============================================================================
  FUT SYSTEM — I.E. N.° 20191 ALFONSO UGARTE
  Database    : AlfonsoUgarteDB
  Engine      : Microsoft SQL Server
  Script      : Todo-proyecto-db.sql
  Description : Complete idempotent script.
                Creates the database, all tables, indexes, catalog data,
                35 rows in each table that receives demo seed data.
                Demo lifecycle dates remain NULL when not applicable.
                Does not drop tables or existing records.
                Run in SQL Server Management Studio or Azure Data Studio.
===============================================================================
*/

USE master;
GO

IF DB_ID(N'AlfonsoUgarteDB') IS NULL
BEGIN
    CREATE DATABASE AlfonsoUgarteDB;
    PRINT 'Database AlfonsoUgarteDB created.';
END
ELSE
    PRINT 'Database AlfonsoUgarteDB already exists.';
GO

USE AlfonsoUgarteDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

IF OBJECT_ID('tempdb..#DemoNumbers') IS NOT NULL DROP TABLE #DemoNumbers;
CREATE TABLE #DemoNumbers (n INT NOT NULL PRIMARY KEY);
INSERT INTO #DemoNumbers (n) VALUES
(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),
(11),(12),(13),(14),(15),(16),(17),(18),(19),(20),
(21),(22),(23),(24),(25),(26),(27),(28),(29),(30),
(31),(32),(33),(34),(35);
GO

/*=============================================================================
  1. DOCUMENT TYPE
=============================================================================*/

IF OBJECT_ID(N'dbo.tipo_documento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tipo_documento
    (
        id_tipo_documento INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_tipo_documento PRIMARY KEY,
        codigo    VARCHAR(10)   NOT NULL CONSTRAINT UQ_tipo_documento_codigo UNIQUE,
        nombre    NVARCHAR(80)  NOT NULL,
        estado    BIT           NOT NULL CONSTRAINT DF_tipo_documento_estado DEFAULT (1)
    );
    PRINT 'Table tipo_documento created.';
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.tipo_documento WHERE codigo = 'DNI')
    INSERT INTO dbo.tipo_documento (codigo, nombre, estado)
    VALUES ('DNI', N'Documento Nacional de Identidad', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.tipo_documento WHERE codigo = 'CNE')
    INSERT INTO dbo.tipo_documento (codigo, nombre, estado)
    VALUES ('CNE', N'Carné de Extranjería', 1);

INSERT INTO dbo.tipo_documento (codigo, nombre, estado)
SELECT
    CONCAT('DEMO-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    CONCAT(N'Tipo de documento DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    1
FROM #DemoNumbers n
WHERE n.n <= 33
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.tipo_documento t
      WHERE t.codigo = CONCAT('DEMO-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2))
  );
GO

/*=============================================================================
  2. UBIGEO — Lima / Cañete and its districts
=============================================================================*/

IF OBJECT_ID(N'dbo.ubigeo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ubigeo
    (
        id_ubigeo    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ubigeo PRIMARY KEY,
        codigo       VARCHAR(6)         NULL,
        departamento NVARCHAR(100)      NOT NULL,
        provincia    NVARCHAR(100)      NOT NULL,
        distrito     NVARCHAR(100)      NOT NULL,
        estado       BIT                NOT NULL CONSTRAINT DF_ubigeo_estado DEFAULT (1)
    );
    PRINT 'Table ubigeo created.';
END;
GO

INSERT INTO dbo.ubigeo (codigo, departamento, provincia, distrito, estado)
SELECT v.codigo, N'Lima', N'Cañete', v.distrito, 1
FROM (VALUES
    ('150501', N'San Vicente de Cañete'),
    ('150507', N'Imperial'),
    ('150509', N'Mala'),
    ('150510', N'Nuevo Imperial'),
    ('150512', N'Quilmaná'),
    ('150504', N'Cerro Azul'),
    ('150514', N'San Luis'),
    ('150502', N'Asia'),
    ('150508', N'Lunahuaná'),
    ('150511', N'Pacarán')
) AS v(codigo, distrito)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.ubigeo u
    WHERE u.departamento = N'Lima'
      AND u.provincia    = N'Cañete'
      AND u.distrito     = v.distrito
);

INSERT INTO dbo.ubigeo (codigo, departamento, provincia, distrito, estado)
SELECT
    CONCAT('9000', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    N'DEPARTAMENTO DEMO',
    CONCAT(N'PROVINCIA DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    CONCAT(N'DISTRITO DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    1
FROM #DemoNumbers n
WHERE n.n <= 25
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.ubigeo u
      WHERE u.codigo = CONCAT('9000', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2))
  );
GO

/*=============================================================================
  3. AREA — Management, Secretary and Administration
=============================================================================*/

IF OBJECT_ID(N'dbo.area', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.area
    (
        id_area     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_area PRIMARY KEY,
        nombre      NVARCHAR(100)      NOT NULL CONSTRAINT UQ_area_nombre UNIQUE,
        descripcion NVARCHAR(250)      NULL,
        estado      BIT                NOT NULL CONSTRAINT DF_area_estado DEFAULT (1)
    );
    PRINT 'Table area created.';
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.area WHERE nombre = N'DIRECCIÓN')
    INSERT INTO dbo.area (nombre, descripcion, estado)
    VALUES (N'DIRECCIÓN', N'Institutional management office', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.area WHERE nombre = N'SECRETARÍA')
    INSERT INTO dbo.area (nombre, descripcion, estado)
    VALUES (N'SECRETARÍA', N'Academic secretary office', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.area WHERE nombre = N'ADMINISTRACIÓN')
    INSERT INTO dbo.area (nombre, descripcion, estado)
    VALUES (N'ADMINISTRACIÓN', N'Administration department', 1);

INSERT INTO dbo.area (nombre, descripcion, estado)
SELECT
    CONCAT(N'ÁREA DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    CONCAT(N'Área de demostración ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    1
FROM #DemoNumbers n
WHERE n.n <= 32
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.area a
      WHERE a.nombre = CONCAT(N'ÁREA DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2))
  );
GO

/*=============================================================================
  4. PROCEDURE TYPE (TIPO_TRAMITE)
=============================================================================*/

IF OBJECT_ID(N'dbo.tipo_tramite', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tipo_tramite
    (
        id_tipo_tramite      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tipo_tramite PRIMARY KEY,
        codigo               VARCHAR(20)        NULL,
        nombre               VARCHAR(100)       NOT NULL,
        categoria            NVARCHAR(60)       NULL,
        descripcion          VARCHAR(250)       NULL,
        requisitos           VARCHAR(500)       NULL,
        plazo_estimado_dias  INT                NULL,
        requiere_documentos  BIT                NOT NULL CONSTRAINT DF_tipo_tramite_req_doc DEFAULT (0),
        vigente_desde        DATE               NULL,
        estado               BIT                NOT NULL CONSTRAINT DF_tipo_tramite_estado DEFAULT (1),
        fecha_registro       DATETIME2          NOT NULL CONSTRAINT DF_tipo_tramite_fecha_reg DEFAULT SYSDATETIME(),
        fecha_actualizacion  DATETIME2          NULL,
        fecha_eliminacion    DATETIME2          NULL,
        fecha_restauracion   DATETIME2          NULL
    );
    PRINT 'Table tipo_tramite created.';
END;
GO

/* Additive migrations in case the table already existed without some columns */
IF COL_LENGTH('dbo.tipo_tramite','codigo') IS NULL ALTER TABLE dbo.tipo_tramite ADD codigo VARCHAR(20) NULL;
IF COL_LENGTH('dbo.tipo_tramite','categoria') IS NULL ALTER TABLE dbo.tipo_tramite ADD categoria NVARCHAR(60) NULL;
IF COL_LENGTH('dbo.tipo_tramite','requiere_documentos') IS NULL ALTER TABLE dbo.tipo_tramite ADD requiere_documentos BIT NOT NULL CONSTRAINT DF_tipo_tramite_req_doc_mig DEFAULT (0);
IF COL_LENGTH('dbo.tipo_tramite','vigente_desde') IS NULL ALTER TABLE dbo.tipo_tramite ADD vigente_desde DATE NULL;
IF COL_LENGTH('dbo.tipo_tramite','fecha_registro') IS NULL ALTER TABLE dbo.tipo_tramite ADD fecha_registro DATETIME2 NULL;
IF COL_LENGTH('dbo.tipo_tramite','fecha_actualizacion') IS NULL ALTER TABLE dbo.tipo_tramite ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.tipo_tramite','fecha_eliminacion') IS NULL ALTER TABLE dbo.tipo_tramite ADD fecha_eliminacion DATETIME2 NULL;
IF COL_LENGTH('dbo.tipo_tramite','fecha_restauracion') IS NULL ALTER TABLE dbo.tipo_tramite ADD fecha_restauracion DATETIME2 NULL;
GO

DECLARE @Tipos TABLE (codigo VARCHAR(20), nombre VARCHAR(100), categoria NVARCHAR(60), descripcion VARCHAR(250), dias INT, docs BIT);
INSERT INTO @Tipos VALUES
('TR-001','SOLICITUD DE VACANTES',          N'ENROLLMENT',    'Application for school enrollment vacancy',      7,  1),
('TR-002','TRASLADO DE MATRÍCULA',           N'ENROLLMENT',    'Application for enrollment transfer',            7,  1),
('TR-003','CONSTANCIA DE ESTUDIOS O DE MATRÍCULA', N'CERTIFICATES','Certificate of studies or enrollment',      5,  0),
('TR-004','CERTIFICADO DE ESTUDIOS',         N'CERTIFICATES',  'Issuance of academic certificate',              10, 1),
('TR-005','RECTIFICACIÓN DE DATOS',          N'RECORDS',       'Correction of registered personal data',         5,  1),
('TR-006','JUSTIFICACIÓN DE INASISTENCIAS PROLONGADAS', N'ABSENCES','Justification for extended absences',      3,  1),
('TR-007','LICENCIAS Y PERMISOS',            N'PERMITS',       'Application for leave or permit',               5,  1),
('TR-008','CONSTANCIA DE PAGO O DE TRABAJO', N'CERTIFICATES',  'Payment or employment certificate',             5,  0),
('TR-009','ENTREGA DE LEGAJOS Y DOCUMENTOS', N'DOCUMENTS',     'Delivery of files and documents',               5,  1),
('TR-010','RECLAMOS O ABSOLUCIÓN DE CONSULTAS ADMINISTRATIVAS', N'COMPLAINTS','Administrative complaint or inquiry', 10, 1),
('TR-011','OTROS',                           N'OTHER',         'Other administrative procedures',               10, 0);

INSERT INTO @Tipos (codigo, nombre, categoria, descripcion, dias, docs)
SELECT
    CONCAT('DM-', RIGHT(CONCAT('000', CONVERT(VARCHAR(3), n.n)), 3)),
    CONCAT('PROCEDIMIENTO DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    N'DEMO',
    CONCAT('Demo procedure description ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    3 + (n.n % 8),
    CASE WHEN n.n % 2 = 0 THEN 1 ELSE 0 END
FROM #DemoNumbers n
WHERE n.n <= 24;

UPDATE existing
SET existing.codigo = t.codigo,
    existing.categoria = t.categoria,
    existing.descripcion = t.descripcion,
    existing.requisitos = CONCAT('Requisitos de demostración para ', t.nombre, '.'),
    existing.plazo_estimado_dias = t.dias,
    existing.requiere_documentos = t.docs,
    existing.vigente_desde = CONVERT(DATE, SYSDATETIME()),
    existing.estado = 1,
    existing.fecha_registro = COALESCE(existing.fecha_registro, SYSDATETIME()),
    existing.fecha_actualizacion = SYSDATETIME(),
    existing.fecha_eliminacion = NULL,
    existing.fecha_restauracion = NULL
FROM dbo.tipo_tramite existing
INNER JOIN @Tipos t ON t.nombre = existing.nombre;

INSERT INTO dbo.tipo_tramite
    (codigo, nombre, categoria, descripcion, requisitos, plazo_estimado_dias,
     requiere_documentos, vigente_desde, estado, fecha_registro, fecha_actualizacion)
SELECT
    t.codigo, t.nombre, t.categoria, t.descripcion,
    CONCAT('Requisitos de demostración para ', t.nombre, '.'),
    t.dias, t.docs, CONVERT(DATE, SYSDATETIME()), 1, SYSDATETIME(), SYSDATETIME()
FROM @Tipos t
WHERE NOT EXISTS (SELECT 1 FROM dbo.tipo_tramite x WHERE x.nombre = t.nombre);
GO

/*=============================================================================
  5. APPLICANT (SOLICITANTE)
=============================================================================*/

IF OBJECT_ID(N'dbo.solicitante', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.solicitante
    (
        id_solicitante    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_solicitante PRIMARY KEY,
        id_tipo_documento INT               NOT NULL,
        id_ubigeo         INT               NOT NULL,
        departamento      NVARCHAR(100)     NULL,
        provincia         NVARCHAR(100)     NULL,
        distrito          NVARCHAR(100)     NULL,
        numero_documento  VARCHAR(20)       NOT NULL,
        nombres           VARCHAR(100)      NOT NULL,
        apellido_paterno  VARCHAR(100)      NOT NULL,
        apellido_materno  VARCHAR(100)      NOT NULL,
        telefono          VARCHAR(20)       NULL,
        correo            VARCHAR(150)      NULL,
        direccion         VARCHAR(250)      NULL,
        estado            CHAR(1)           NOT NULL CONSTRAINT DF_solicitante_estado DEFAULT ('A'),
        fecha_registro    DATETIME2         NOT NULL CONSTRAINT DF_solicitante_fecha_reg DEFAULT SYSDATETIME(),
        fecha_actualizacion DATETIME2       NULL,
        fecha_eliminacion   DATETIME2       NULL,
        fecha_restauracion  DATETIME2       NULL,
        CONSTRAINT FK_solicitante_tipo_documento FOREIGN KEY (id_tipo_documento) REFERENCES dbo.tipo_documento(id_tipo_documento),
        CONSTRAINT FK_solicitante_ubigeo         FOREIGN KEY (id_ubigeo)         REFERENCES dbo.ubigeo(id_ubigeo),
        CONSTRAINT CK_solicitante_estado         CHECK (estado IN ('A','I'))
    );
    PRINT 'Table solicitante created.';
END;
GO

/* Additive migration */
IF COL_LENGTH('dbo.solicitante','departamento')      IS NULL ALTER TABLE dbo.solicitante ADD departamento      NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.solicitante','provincia')         IS NULL ALTER TABLE dbo.solicitante ADD provincia         NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.solicitante','distrito')          IS NULL ALTER TABLE dbo.solicitante ADD distrito          NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.solicitante','fecha_actualizacion') IS NULL ALTER TABLE dbo.solicitante ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.solicitante','fecha_eliminacion')   IS NULL ALTER TABLE dbo.solicitante ADD fecha_eliminacion   DATETIME2 NULL;
IF COL_LENGTH('dbo.solicitante','fecha_restauracion')  IS NULL ALTER TABLE dbo.solicitante ADD fecha_restauracion  DATETIME2 NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_solicitante_numero_documento' AND object_id = OBJECT_ID('dbo.solicitante'))
    CREATE INDEX IX_solicitante_numero_documento ON dbo.solicitante (numero_documento);
GO

/* ---- 35 demo applicants ---- */

DECLARE @Sol TABLE
(
    numero_documento VARCHAR(20) PRIMARY KEY,
    nombres          VARCHAR(100),
    ap_paterno       VARCHAR(100),
    ap_materno       VARCHAR(100),
    distrito         NVARCHAR(100),
    direccion        VARCHAR(250),
    telefono         VARCHAR(20),
    correo           VARCHAR(150),
    departamento     NVARCHAR(100),
    provincia        NVARCHAR(100)
);

INSERT INTO @Sol VALUES
('70123456', 'Lucía Fernanda',  'Sánchez', 'Pérez',    N'Asia',                'Calle Las Flores 89',       '914567823', 'lucia@example.com',   N'Lima', N'Cañete'),
('71234567', 'Ana Lucía',       'Torres',  'Mendoza',  N'Nuevo Imperial',      'Av. Principal 250',         '956789123', 'ana@example.com',     N'Lima', N'Cañete'),
('72345678', 'Daniela Sofía',   'Rojas',   'Vargas',   N'Cerro Azul',          'Jr. Lima 320',              '934567812', 'daniela@example.com', N'Lima', N'Cañete'),
('73456789', 'Carlos Alberto',  'García',  'López',    N'Mala',                'Jr. Comercio 120',          '912345678', 'carlos@example.com',  N'Lima', N'Cañete'),
('74561238', 'José Miguel',     'Flores',  'Castillo', N'Quilmaná',            'Calle Los Pinos 45',        '945678123', 'jose@example.com',    N'Lima', N'Cañete'),
('75678912', 'Pedro Antonio',   'Morales', 'Díaz',     N'San Luis',            'Av. Costanera 150',         '923456781', 'pedro@example.com',   N'Lima', N'Cañete'),
('76543456', 'Viviana',         'Cubas',   'Rufasto',  N'San Vicente de Cañete','Jr. Los Álamos 123',       '925554572', 'viviana@example.com', N'Lima', N'Cañete'),
('77891234', 'Jorge Luis',      'Vásquez', 'Huamán',   N'Lunahuaná',           'Jr. Grau 210',              '978123456', 'jorge@example.com',   N'Lima', N'Cañete'),
('78912345', 'Rosa Elena',      'Castro',  'Reyes',    N'Pacarán',             'Calle Los Olivos 75',       '965432187', 'rosa@example.com',    N'Lima', N'Cañete'),
('70812345', 'Mariana',         'Quispe',  'Ramírez',  N'Imperial',            'Av. Mariscal Benavides 456','987654321', 'mariana@example.com', N'Lima', N'Cañete'),
('80000001', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 01', 'DIRECCION DEMO 01', '900000001', 'demo01@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 01'),
('80000002', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 02', 'DIRECCION DEMO 02', '900000002', 'demo02@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 02'),
('80000003', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 03', 'DIRECCION DEMO 03', '900000003', 'demo03@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 03'),
('80000004', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 04', 'DIRECCION DEMO 04', '900000004', 'demo04@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 04'),
('80000005', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 05', 'DIRECCION DEMO 05', '900000005', 'demo05@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 05'),
('80000006', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 06', 'DIRECCION DEMO 06', '900000006', 'demo06@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 06'),
('80000007', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 07', 'DIRECCION DEMO 07', '900000007', 'demo07@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 07'),
('80000008', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 08', 'DIRECCION DEMO 08', '900000008', 'demo08@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 08'),
('80000009', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 09', 'DIRECCION DEMO 09', '900000009', 'demo09@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 09'),
('80000010', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 10', 'DIRECCION DEMO 10', '900000010', 'demo10@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 10'),
('80000011', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 11', 'DIRECCION DEMO 11', '900000011', 'demo11@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 11'),
('80000012', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 12', 'DIRECCION DEMO 12', '900000012', 'demo12@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 12'),
('80000013', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 13', 'DIRECCION DEMO 13', '900000013', 'demo13@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 13'),
('80000014', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 14', 'DIRECCION DEMO 14', '900000014', 'demo14@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 14'),
('80000015', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 15', 'DIRECCION DEMO 15', '900000015', 'demo15@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 15'),
('80000016', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 16', 'DIRECCION DEMO 16', '900000016', 'demo16@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 16'),
('80000017', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 17', 'DIRECCION DEMO 17', '900000017', 'demo17@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 17'),
('80000018', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 18', 'DIRECCION DEMO 18', '900000018', 'demo18@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 18'),
('80000019', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 19', 'DIRECCION DEMO 19', '900000019', 'demo19@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 19'),
('80000020', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 20', 'DIRECCION DEMO 20', '900000020', 'demo20@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 20'),
('80000021', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 21', 'DIRECCION DEMO 21', '900000021', 'demo21@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 21'),
('80000022', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 22', 'DIRECCION DEMO 22', '900000022', 'demo22@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 22'),
('80000023', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 23', 'DIRECCION DEMO 23', '900000023', 'demo23@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 23'),
('80000024', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 24', 'DIRECCION DEMO 24', '900000024', 'demo24@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 24'),
('80000025', 'Usuario Demo', 'Apellido', 'Prueba', N'DISTRITO DEMO 25', 'DIRECCION DEMO 25', '900000025', 'demo25@example.invalid', N'DEPARTAMENTO DEMO', N'PROVINCIA DEMO 25');

DECLARE @IdDNI INT = (SELECT TOP 1 id_tipo_documento FROM dbo.tipo_documento WHERE codigo = 'DNI');

BEGIN TRY
    BEGIN TRANSACTION;

    /* Update existing applicants */
    UPDATE s
    SET
        s.id_tipo_documento = @IdDNI,
        s.id_ubigeo         = u.id_ubigeo,
        s.nombres           = v.nombres,
        s.apellido_paterno  = v.ap_paterno,
        s.apellido_materno  = v.ap_materno,
        s.departamento      = v.departamento,
        s.provincia         = v.provincia,
        s.distrito          = v.distrito,
        s.direccion         = v.direccion,
        s.telefono          = v.telefono,
        s.correo            = v.correo,
        s.estado            = 'A',
        s.fecha_actualizacion = SYSDATETIME(),
        s.fecha_eliminacion = NULL,
        s.fecha_restauracion = NULL
    FROM dbo.solicitante s
    INNER JOIN @Sol v ON v.numero_documento = s.numero_documento
    INNER JOIN dbo.ubigeo u
        ON u.departamento = v.departamento
       AND u.provincia = v.provincia
       AND u.distrito = v.distrito;

    /* Insert new applicants */
    INSERT INTO dbo.solicitante
        (id_tipo_documento, id_ubigeo, departamento, provincia, distrito,
         numero_documento, nombres, apellido_paterno, apellido_materno,
         telefono, correo, direccion, estado, fecha_registro, fecha_actualizacion)
    SELECT
        @IdDNI, u.id_ubigeo, v.departamento, v.provincia, v.distrito,
        v.numero_documento, v.nombres, v.ap_paterno, v.ap_materno,
        v.telefono, v.correo, v.direccion, 'A', SYSDATETIME(), SYSDATETIME()
    FROM @Sol v
    INNER JOIN dbo.ubigeo u
        ON u.departamento = v.departamento
       AND u.provincia = v.provincia
       AND u.distrito = v.distrito
    WHERE NOT EXISTS
        (SELECT 1 FROM dbo.solicitante s WHERE s.numero_documento = v.numero_documento);

    COMMIT TRANSACTION;
    PRINT '35 applicants verified and registered.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/*=============================================================================
  6. FUT REQUEST (TRAMITE_FUT)
=============================================================================*/

IF OBJECT_ID(N'dbo.tramite_fut', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tramite_fut
    (
        id_solicitud        BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tramite_fut PRIMARY KEY,
        id_solicitante      INT                  NULL,
        id_tipo_tramite     INT                  NULL,
        codigo_seguimiento  VARCHAR(60)          NOT NULL,
        solicito            NVARCHAR(500)        NOT NULL,
        nombre_completo     NVARCHAR(200)        NOT NULL,
        dni                 VARCHAR(20)          NOT NULL,
        tipo_documento      VARCHAR(10)          NOT NULL CONSTRAINT DF_tramite_fut_tipo_documento DEFAULT ('DNI'),
        tipo_solicitante    NVARCHAR(100)        NULL,
        departamento        NVARCHAR(100)        NULL,
        numero_depto        NVARCHAR(50)         NULL,
        telefono_fijo       VARCHAR(20)          NULL,
        folios              INT                  NOT NULL,
        archivo_nombre      NVARCHAR(255)        NULL,
        archivo_tipo        VARCHAR(150)         NULL,
        archivo_tamano      BIGINT               NULL,
        idempotency_key     VARCHAR(80)          NULL,
        correo              NVARCHAR(150)        NULL,
        celular             VARCHAR(9)           NOT NULL,
        domicilio           NVARCHAR(250)        NOT NULL,
        distrito            NVARCHAR(100)        NOT NULL,
        provincia           NVARCHAR(100)        NOT NULL,
        fundamento          NVARCHAR(2000)       NOT NULL,
        documentos_adjuntos NVARCHAR(1000)       NULL,
        fecha_declarada     DATE                 NOT NULL,
        nota_firma          NVARCHAR(500)        NULL,
        estado              VARCHAR(30)          NOT NULL CONSTRAINT DF_tramite_fut_estado DEFAULT ('RECIBIDO'),
        observacion         NVARCHAR(2000)       NULL,
        fecha_registro      DATETIME2            NOT NULL CONSTRAINT DF_tramite_fut_fecha_reg DEFAULT SYSDATETIME(),
        fecha_actualizacion DATETIME2            NULL,
        fecha_eliminacion   DATETIME2            NULL,
        fecha_restauracion  DATETIME2            NULL,
        CONSTRAINT UQ_tramite_fut_codigo_seg     UNIQUE (codigo_seguimiento),
        CONSTRAINT FK_tramite_fut_solicitante    FOREIGN KEY (id_solicitante)  REFERENCES dbo.solicitante(id_solicitante),
        CONSTRAINT FK_tramite_fut_tipo_tramite   FOREIGN KEY (id_tipo_tramite) REFERENCES dbo.tipo_tramite(id_tipo_tramite),
        CONSTRAINT CK_tramite_fut_estado         CHECK (estado IN ('RECIBIDO','EN_REVISION','OBSERVADO','ATENDIDO','RECHAZADO')),
        CONSTRAINT CK_tramite_fut_celular        CHECK (LEN(celular) = 9 AND celular NOT LIKE '%[^0-9]%')
    );
    PRINT 'Table tramite_fut created.';
END;
GO

/* Additive migration */
IF COL_LENGTH('dbo.tramite_fut','id_tipo_tramite')    IS NULL ALTER TABLE dbo.tramite_fut ADD id_tipo_tramite INT NULL;
IF COL_LENGTH('dbo.tramite_fut','tipo_documento')     IS NULL ALTER TABLE dbo.tramite_fut ADD tipo_documento VARCHAR(10) NOT NULL CONSTRAINT DF_tramite_fut_tipo_doc_mig DEFAULT ('DNI');
IF COL_LENGTH('dbo.tramite_fut','fecha_actualizacion') IS NULL ALTER TABLE dbo.tramite_fut ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.tramite_fut','fecha_eliminacion')   IS NULL ALTER TABLE dbo.tramite_fut ADD fecha_eliminacion   DATETIME2 NULL;
IF COL_LENGTH('dbo.tramite_fut','fecha_restauracion')  IS NULL ALTER TABLE dbo.tramite_fut ADD fecha_restauracion  DATETIME2 NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_tramite_fut_idempotency_key' AND object_id = OBJECT_ID('dbo.tramite_fut'))
    CREATE UNIQUE INDEX UX_tramite_fut_idempotency_key ON dbo.tramite_fut (idempotency_key) WHERE idempotency_key IS NOT NULL;
GO

/* ---- 35 demo FUT requests (safe to re-run) ---- */

DECLARE @DemoRequests TABLE
(
    codigo_seguimiento VARCHAR(60) PRIMARY KEY,
    codigo_tramite     VARCHAR(20),
    dni                VARCHAR(20),
    dias_atras         INT,
    estado             VARCHAR(30),
    observacion        NVARCHAR(2000)
);

INSERT INTO @DemoRequests
SELECT
    CONCAT('FUT-2026-DEMO', RIGHT(CONCAT('0000', CONVERT(VARCHAR(4), n.n)), 4)),
    CASE
        WHEN n.n <= 11
            THEN CONCAT('TR-', RIGHT(CONCAT('000', CONVERT(VARCHAR(3), n.n)), 3))
        ELSE CONCAT('DM-', RIGHT(CONCAT('000', CONVERT(VARCHAR(3), n.n - 11)), 3))
    END,
    CASE n.n
        WHEN 1 THEN '70123456'
        WHEN 2 THEN '71234567'
        WHEN 3 THEN '72345678'
        WHEN 4 THEN '73456789'
        WHEN 5 THEN '74561238'
        WHEN 6 THEN '75678912'
        WHEN 7 THEN '76543456'
        WHEN 8 THEN '77891234'
        WHEN 9 THEN '78912345'
        WHEN 10 THEN '70812345'
        ELSE CONVERT(VARCHAR(8), 80000000 + (n.n - 10))
    END,
    n.n,
    CASE (n.n - 1) % 5
        WHEN 0 THEN 'RECIBIDO'
        WHEN 1 THEN 'EN_REVISION'
        WHEN 2 THEN 'OBSERVADO'
        WHEN 3 THEN 'ATENDIDO'
        ELSE 'RECHAZADO'
    END,
    CONCAT(N'Registro de demostración ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2), N'.')
FROM #DemoNumbers n;

UPDATE existing
SET
    existing.id_solicitante      = s.id_solicitante,
    existing.id_tipo_tramite     = t.id_tipo_tramite,
    existing.solicito             = t.nombre,
    existing.nombre_completo      = CONCAT(s.nombres, ' ', s.apellido_paterno, ' ', s.apellido_materno),
    existing.dni                  = d.dni,
    existing.tipo_documento       = td.codigo,
    existing.tipo_solicitante     = N'DEMO',
    existing.departamento         = s.departamento,
    existing.numero_depto         = N'S/N',
    existing.telefono_fijo        = '0000000',
    existing.folios               = d.dias_atras,
    existing.archivo_nombre       = CONCAT('adjunto-demo-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), '.pdf'),
    existing.archivo_tipo         = 'application/pdf',
    existing.archivo_tamano       = 1024 + d.dias_atras,
    existing.idempotency_key      = CONCAT('seed-fut-2026-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2)),
    existing.correo               = s.correo,
    existing.celular              = s.telefono,
    existing.domicilio             = s.direccion,
    existing.distrito              = s.distrito,
    existing.provincia             = s.provincia,
    existing.fundamento            = CONCAT(N'Solicitud de demostración ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), N'.'),
    existing.documentos_adjuntos   = CONCAT(N'DOCUMENTO DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), N'.'),
    existing.fecha_declarada       = CONVERT(DATE, DATEADD(DAY, -d.dias_atras, SYSDATETIME())),
    existing.nota_firma            = N'FIRMA DE DEMOSTRACIÓN',
    existing.estado                = d.estado,
    existing.observacion           = d.observacion,
    existing.fecha_registro        = COALESCE(existing.fecha_registro, DATEADD(DAY, -d.dias_atras, SYSDATETIME())),
    existing.fecha_actualizacion   = SYSDATETIME(),
    existing.fecha_eliminacion     = NULL,
    existing.fecha_restauracion    = NULL
FROM dbo.tramite_fut existing
INNER JOIN @DemoRequests d ON d.codigo_seguimiento = existing.codigo_seguimiento
INNER JOIN dbo.solicitante s ON s.numero_documento = d.dni
INNER JOIN dbo.tipo_documento td ON td.id_tipo_documento = s.id_tipo_documento
INNER JOIN dbo.tipo_tramite t ON t.codigo = d.codigo_tramite;

INSERT INTO dbo.tramite_fut
(
    id_solicitante, id_tipo_tramite, codigo_seguimiento, solicito,
    nombre_completo, dni, tipo_documento, tipo_solicitante, departamento,
    numero_depto, telefono_fijo, folios, archivo_nombre, archivo_tipo,
    archivo_tamano, idempotency_key, correo, celular, domicilio, distrito,
    provincia, fundamento, documentos_adjuntos, fecha_declarada, nota_firma,
    estado, observacion, fecha_registro, fecha_actualizacion
)
SELECT
    s.id_solicitante,
    t.id_tipo_tramite,
    d.codigo_seguimiento,
    t.nombre,
    CONCAT(s.nombres, ' ', s.apellido_paterno, ' ', s.apellido_materno),
    d.dni,
    td.codigo,
    N'DEMO',
    s.departamento,
    N'S/N',
    '0000000',
    d.dias_atras,
    CONCAT('adjunto-demo-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), '.pdf'),
    'application/pdf',
    1024 + d.dias_atras,
    CONCAT('seed-fut-2026-', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2)),
    s.correo,
    s.telefono,
    s.direccion,
    s.distrito,
    s.provincia,
    CONCAT(N'Solicitud de demostración ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), N'.'),
    CONCAT(N'DOCUMENTO DEMO ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), d.dias_atras)), 2), N'.'),
    CONVERT(DATE, DATEADD(DAY, -d.dias_atras, SYSDATETIME())),
    N'FIRMA DE DEMOSTRACIÓN',
    d.estado,
    d.observacion,
    DATEADD(DAY, -d.dias_atras, SYSDATETIME()),
    DATEADD(DAY, -d.dias_atras, SYSDATETIME())
FROM @DemoRequests d
INNER JOIN dbo.solicitante s ON s.numero_documento = d.dni
INNER JOIN dbo.tipo_documento td ON td.id_tipo_documento = s.id_tipo_documento
INNER JOIN dbo.tipo_tramite t ON t.codigo = d.codigo_tramite
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.tramite_fut existing
    WHERE existing.codigo_seguimiento = d.codigo_seguimiento
);
GO

/*=============================================================================
  7. TRACKING (SEGUIMIENTO_TRAMITE)
=============================================================================*/

IF OBJECT_ID(N'dbo.seguimiento_tramite', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.seguimiento_tramite
    (
        id_seguimiento  BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_seguimiento_tramite PRIMARY KEY,
        id_solicitud    BIGINT               NOT NULL,
        estado_anterior VARCHAR(30)          NULL,
        estado_nuevo    VARCHAR(30)          NOT NULL,
        observacion     NVARCHAR(2000)       NULL,
        fecha_cambio    DATETIME2            NOT NULL CONSTRAINT DF_seguimiento_fecha_cambio DEFAULT SYSDATETIME(),
        estado          CHAR(1)              NOT NULL CONSTRAINT DF_seguimiento_estado DEFAULT ('A'),
        fecha_actualizacion DATETIME2        NULL,
        fecha_eliminacion   DATETIME2        NULL,
        fecha_restauracion  DATETIME2        NULL,
        CONSTRAINT FK_seguimiento_tramite_fut FOREIGN KEY (id_solicitud) REFERENCES dbo.tramite_fut(id_solicitud),
        CONSTRAINT CK_seguimiento_estado      CHECK (estado IN ('A','I'))
    );
    PRINT 'Table seguimiento_tramite created.';
END;
GO

/* Additive migration */
IF COL_LENGTH('dbo.seguimiento_tramite','estado')             IS NULL ALTER TABLE dbo.seguimiento_tramite ADD estado             CHAR(1) NOT NULL CONSTRAINT DF_seg_estado_mig DEFAULT ('A');
IF COL_LENGTH('dbo.seguimiento_tramite','fecha_actualizacion') IS NULL ALTER TABLE dbo.seguimiento_tramite ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.seguimiento_tramite','fecha_eliminacion')   IS NULL ALTER TABLE dbo.seguimiento_tramite ADD fecha_eliminacion   DATETIME2 NULL;
IF COL_LENGTH('dbo.seguimiento_tramite','fecha_restauracion')  IS NULL ALTER TABLE dbo.seguimiento_tramite ADD fecha_restauracion  DATETIME2 NULL;
GO

INSERT INTO dbo.seguimiento_tramite
    (id_solicitud, estado_anterior, estado_nuevo, observacion, fecha_cambio, estado, fecha_actualizacion)
SELECT
    s.id_solicitud,
    'RECIBIDO',
    s.estado,
    s.observacion,
    s.fecha_registro,
    'A',
    s.fecha_registro
FROM dbo.tramite_fut s
WHERE s.codigo_seguimiento LIKE 'FUT-2026-DEMO%'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.seguimiento_tramite history
      WHERE history.id_solicitud = s.id_solicitud
        AND history.estado_nuevo = s.estado
        AND history.fecha_cambio = s.fecha_registro
  );
GO

/*=============================================================================
  8. PROCEDURE RESPONSE (RESPUESTA_TRAMITE)
=============================================================================*/

IF OBJECT_ID(N'dbo.respuesta_tramite', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.respuesta_tramite
    (
        id_respuesta    BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_respuesta_tramite PRIMARY KEY,
        id_solicitud    BIGINT               NOT NULL,
        id_usuario      INT                  NULL,
        respuesta       NVARCHAR(2000)       NOT NULL,
        fecha_respuesta DATETIME2            NOT NULL CONSTRAINT DF_respuesta_fecha DEFAULT SYSDATETIME(),
        CONSTRAINT FK_respuesta_tramite_fut FOREIGN KEY (id_solicitud) REFERENCES dbo.tramite_fut(id_solicitud)
    );
    PRINT 'Table respuesta_tramite created.';
END;
GO

/*=============================================================================
  9. FUT PROCEDURE MANAGEMENT (GESTION_TRAMITE_FUT)
     estado_gestion accepts: PENDIENTE | EN_PROCESO | OBSERVADO | APROBADO | RECHAZADO
=============================================================================*/

IF OBJECT_ID(N'dbo.gestion_tramite_fut', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.gestion_tramite_fut
    (
        id_gestion                     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_gestion_tramite_fut PRIMARY KEY,
        id_solicitante                 INT               NOT NULL,
        nombre_responsable             NVARCHAR(150)     NULL,
        nombres_responsable            NVARCHAR(100)     NULL,
        apellido_paterno_responsable   NVARCHAR(100)     NULL,
        apellido_materno_responsable   NVARCHAR(100)     NULL,
        id_area_responsable            INT               NULL,
        fecha_recepcion                DATE              NOT NULL,
        tipo_gestion                   VARCHAR(30)       NOT NULL,
        prioridad                      VARCHAR(15)       NOT NULL CONSTRAINT DF_gestion_prioridad     DEFAULT ('NORMAL'),
        fecha_limite                   DATE              NULL,
        estado_gestion                 VARCHAR(20)       NOT NULL CONSTRAINT DF_gestion_estado_gestion DEFAULT ('PENDIENTE'),
        decision                       NVARCHAR(500)     NULL,
        fundamento_decision            NVARCHAR(2000)    NULL,
        fecha_resolucion               DATE              NULL,
        observaciones                  NVARCHAR(2000)    NULL,
        estado                         CHAR(1)           NOT NULL CONSTRAINT DF_gestion_estado DEFAULT ('A'),
        fecha_registro                 DATETIME2         NOT NULL CONSTRAINT DF_gestion_fecha_reg DEFAULT SYSDATETIME(),
        fecha_actualizacion            DATETIME2         NULL,
        fecha_eliminacion              DATETIME2         NULL,
        fecha_restauracion             DATETIME2         NULL,
        CONSTRAINT FK_gestion_tramite_fut_solicitante FOREIGN KEY (id_solicitante)     REFERENCES dbo.solicitante(id_solicitante),
        CONSTRAINT FK_gestion_tramite_fut_area        FOREIGN KEY (id_area_responsable) REFERENCES dbo.area(id_area),
        CONSTRAINT CK_gestion_tipo           CHECK (tipo_gestion   IN ('RECEPCION','EVALUACION','DERIVACION','APROBACION','RECHAZO','SUBSANACION')),
        CONSTRAINT CK_gestion_prioridad      CHECK (prioridad      IN ('NORMAL','URGENTE','MUY_URGENTE')),
        CONSTRAINT CK_gestion_estado_gestion CHECK (estado_gestion IN ('PENDIENTE','EN_PROCESO','OBSERVADO','APROBADO','RECHAZADO')),
        CONSTRAINT CK_gestion_estado          CHECK (estado         IN ('A','I'))
    );
    PRINT 'Table gestion_tramite_fut created.';
END;
GO

/* Additive migration */
IF COL_LENGTH('dbo.gestion_tramite_fut','nombre_responsable')           IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD nombre_responsable           NVARCHAR(150) NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','nombres_responsable')          IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD nombres_responsable          NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','apellido_paterno_responsable') IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD apellido_paterno_responsable NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','apellido_materno_responsable') IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD apellido_materno_responsable NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','prioridad')      IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD prioridad      VARCHAR(15) NOT NULL CONSTRAINT DF_gestion_prioridad_mig      DEFAULT ('NORMAL');
IF COL_LENGTH('dbo.gestion_tramite_fut','estado_gestion') IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD estado_gestion VARCHAR(20) NOT NULL CONSTRAINT DF_gestion_estado_gestion_mig DEFAULT ('PENDIENTE');
IF COL_LENGTH('dbo.gestion_tramite_fut','estado')         IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD estado         CHAR(1)     NOT NULL CONSTRAINT DF_gestion_estado_mig         DEFAULT ('A');
IF COL_LENGTH('dbo.gestion_tramite_fut','fecha_actualizacion') IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','fecha_eliminacion')   IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD fecha_eliminacion   DATETIME2 NULL;
IF COL_LENGTH('dbo.gestion_tramite_fut','fecha_restauracion')  IS NULL ALTER TABLE dbo.gestion_tramite_fut ADD fecha_restauracion  DATETIME2 NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_gestion_fut_estado_fecha' AND object_id = OBJECT_ID('dbo.gestion_tramite_fut'))
    CREATE INDEX IX_gestion_fut_estado_fecha ON dbo.gestion_tramite_fut (estado, fecha_registro DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_gestion_fut_solicitante_fecha' AND object_id = OBJECT_ID('dbo.gestion_tramite_fut'))
    CREATE INDEX IX_gestion_fut_solicitante_fecha ON dbo.gestion_tramite_fut (id_solicitante, fecha_registro DESC);
GO

/*=============================================================================
  10. SYSTEM USER (USUARIO)
=============================================================================*/

IF OBJECT_ID(N'dbo.usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.usuario
    (
        id_usuario          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_usuario PRIMARY KEY,
        id_rol              INT               NOT NULL,
        id_area             INT               NOT NULL CONSTRAINT DF_usuario_id_area    DEFAULT (1),
        id_ubigeo           INT               NOT NULL CONSTRAINT DF_usuario_id_ubigeo  DEFAULT (1),
        nombre_usuario      VARCHAR(50)       NOT NULL UNIQUE,
        nombres             VARCHAR(80)       NOT NULL,
        apellido_paterno    VARCHAR(60)       NOT NULL,
        apellido_materno    VARCHAR(60)       NOT NULL,
        correo              VARCHAR(120)      NOT NULL UNIQUE,
        password_hash       VARCHAR(255)      NOT NULL,
        fecha_registro      DATETIME2         NOT NULL CONSTRAINT DF_usuario_fecha_reg   DEFAULT SYSUTCDATETIME(),
        estado              BIT               NOT NULL CONSTRAINT DF_usuario_estado       DEFAULT (1),
        fecha_creacion      DATETIME2         NOT NULL CONSTRAINT DF_usuario_fecha_crea   DEFAULT SYSUTCDATETIME(),
        fecha_actualizacion DATETIME2         NULL,
        fecha_eliminacion   DATETIME2         NULL,
        fecha_restauracion  DATETIME2         NULL,
        CONSTRAINT FK_usuario_area   FOREIGN KEY (id_area)   REFERENCES dbo.area(id_area),
        CONSTRAINT FK_usuario_ubigeo FOREIGN KEY (id_ubigeo) REFERENCES dbo.ubigeo(id_ubigeo)
    );
    PRINT 'Table usuario created.';
END;
GO

/* Additive migration */
IF COL_LENGTH('dbo.usuario','id_area')             IS NULL ALTER TABLE dbo.usuario ADD id_area      INT NOT NULL CONSTRAINT DF_usuario_id_area_mig    DEFAULT (1);
IF COL_LENGTH('dbo.usuario','id_ubigeo')           IS NULL ALTER TABLE dbo.usuario ADD id_ubigeo    INT NOT NULL CONSTRAINT DF_usuario_id_ubigeo_mig  DEFAULT (1);
IF COL_LENGTH('dbo.usuario','fecha_creacion')      IS NULL ALTER TABLE dbo.usuario ADD fecha_creacion DATETIME2 NOT NULL CONSTRAINT DF_usuario_fecha_crea_mig DEFAULT SYSUTCDATETIME();
IF COL_LENGTH('dbo.usuario','fecha_actualizacion') IS NULL ALTER TABLE dbo.usuario ADD fecha_actualizacion DATETIME2 NULL;
IF COL_LENGTH('dbo.usuario','fecha_eliminacion')   IS NULL ALTER TABLE dbo.usuario ADD fecha_eliminacion   DATETIME2 NULL;
IF COL_LENGTH('dbo.usuario','fecha_restauracion')  IS NULL ALTER TABLE dbo.usuario ADD fecha_restauracion  DATETIME2 NULL;
IF COL_LENGTH('dbo.usuario','estado')              IS NULL ALTER TABLE dbo.usuario ADD estado BIT NOT NULL CONSTRAINT DF_usuario_estado_mig DEFAULT (1);
GO

/* ---- Demo users (BCrypt hashed passwords) ---- */
-- directora.demo  → DirectoraDemo2026!
-- secretaria.demo → SecretariaDemo2026!
-- admin.demo      → AdminDemo2026!

IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE nombre_usuario = 'directora.demo')
    INSERT INTO dbo.usuario
        (id_rol, id_area, id_ubigeo, nombre_usuario, nombres, apellido_paterno,
         apellido_materno, correo, password_hash, fecha_registro, estado, fecha_creacion, fecha_actualizacion)
    VALUES (1,
        (SELECT TOP 1 id_area FROM dbo.area WHERE nombre = N'DIRECCIÓN'),
        (SELECT TOP 1 id_ubigeo FROM dbo.ubigeo ORDER BY id_ubigeo),
        'directora.demo', N'Directora Demo', N'Demo', N'Apellido',
        'directora.demo@ie20191.edu.pe',
        '$2a$10$CMAcfF39TLpMWC08Ma9K/O50MQ5i3KRmat6oI/CA5Cb0YAIOrjCBS',
        SYSDATETIME(), 1, SYSDATETIME(), SYSDATETIME());

IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE nombre_usuario = 'secretaria.demo')
    INSERT INTO dbo.usuario
        (id_rol, id_area, id_ubigeo, nombre_usuario, nombres, apellido_paterno,
         apellido_materno, correo, password_hash, fecha_registro, estado, fecha_creacion, fecha_actualizacion)
    VALUES (2,
        (SELECT TOP 1 id_area FROM dbo.area WHERE nombre = N'SECRETARÍA'),
        (SELECT TOP 1 id_ubigeo FROM dbo.ubigeo ORDER BY id_ubigeo),
        'secretaria.demo', N'Secretaria Demo', N'Demo', N'Apellido',
        'secretaria.demo@ie20191.edu.pe',
        '$2a$10$ylzLIwi.KRuRqAUhcjGuAeAk6Wr5PKkSYkd3XqbK45rT5e2Q/RH8q',
        SYSDATETIME(), 1, SYSDATETIME(), SYSDATETIME());

IF NOT EXISTS (SELECT 1 FROM dbo.usuario WHERE nombre_usuario = 'admin.demo')
    INSERT INTO dbo.usuario
        (id_rol, id_area, id_ubigeo, nombre_usuario, nombres, apellido_paterno,
         apellido_materno, correo, password_hash, fecha_registro, estado, fecha_creacion, fecha_actualizacion)
    VALUES (3,
        (SELECT TOP 1 id_area FROM dbo.area WHERE nombre = N'ADMINISTRACIÓN'),
        (SELECT TOP 1 id_ubigeo FROM dbo.ubigeo ORDER BY id_ubigeo),
        'admin.demo', N'Administrador Demo', N'Demo', N'Apellido',
        'admin.demo@ie20191.edu.pe',
        '$2a$10$CMAcfF39TLpMWC08Ma9K/O50MQ5i3KRmat6oI/CA5Cb0YAIOrjCBS',
        SYSDATETIME(), 1, SYSDATETIME(), SYSDATETIME());

INSERT INTO dbo.usuario
    (id_rol, id_area, id_ubigeo, nombre_usuario, nombres, apellido_paterno,
     apellido_materno, correo, password_hash, fecha_registro, estado, fecha_creacion, fecha_actualizacion)
SELECT
    3,
    (SELECT TOP 1 id_area FROM dbo.area WHERE nombre = N'ADMINISTRACIÓN'),
    (SELECT TOP 1 id_ubigeo FROM dbo.ubigeo WHERE departamento = N'Lima' ORDER BY id_ubigeo),
    CONCAT('usuario.demo.', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    CONCAT(N'Usuario Demo ', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2)),
    N'Apellido',
    N'Prueba',
    CONCAT('usuario.demo.', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2), '@example.invalid'),
    'DISABLED_DEMO_ACCOUNT',
    SYSDATETIME(),
    0,
    SYSDATETIME(),
    SYSDATETIME()
FROM #DemoNumbers n
WHERE n.n <= 32
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.usuario u
      WHERE u.nombre_usuario = CONCAT('usuario.demo.', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2))
  );

UPDATE dbo.usuario
SET fecha_actualizacion = COALESCE(fecha_actualizacion, SYSDATETIME())
WHERE nombre_usuario IN ('directora.demo', 'secretaria.demo', 'admin.demo');
GO

/*=============================================================================
  11. DEMO DATA: 35 FUT MANAGEMENT RECORDS
      estado_gestion uses ONLY the values allowed by the CHECK constraint:
      PENDIENTE | EN_PROCESO | OBSERVADO | APROBADO | RECHAZADO

      The 35 management records cover all 35 demo applicants.
=============================================================================*/

DECLARE @Gestiones TABLE
(
    numero_documento      VARCHAR(20) PRIMARY KEY,
    resp_nombres          NVARCHAR(100),
    resp_paterno          NVARCHAR(100),
    resp_materno          NVARCHAR(100),
    area                  NVARCHAR(100),
    tipo_gestion          VARCHAR(30),
    prioridad             VARCHAR(15),
    fecha_recepcion       DATE,
    fecha_limite          DATE,
    estado_gestion        VARCHAR(20),   -- PENDIENTE|EN_PROCESO|OBSERVADO|APROBADO|RECHAZADO
    fecha_resolucion      DATE,
    decision              NVARCHAR(500),
    fundamento            NVARCHAR(2000),
    observaciones         NVARCHAR(2000)
);

INSERT INTO @Gestiones VALUES
/* 1 - APPROVED */
('73456789', N'Ana María',    N'Flores',   N'Quispe',  N'SECRETARÍA',    'APROBACION', 'NORMAL',   '20261104', '20261110', 'APROBADO',  '20261104',
 N'APROBADO',
 N'The submitted documentation meets all the established academic requirements.',
 N'Procedure handled satisfactorily.'),

/* 2 - APPROVED */
('74561238', N'Rosa Isabel',  N'García',   N'Pérez',   N'SECRETARÍA',    'APROBACION', 'URGENTE',  '20261104', '20261114', 'APROBADO',  '20261104',
 N'APROBADO',
 N'The request meets the required administrative and academic conditions.',
 N'Request evaluated and approved correctly.'),

/* 3 - APPROVED */
('75678912', N'Lucía Fernanda',N'Vargas',  N'León',    N'ADMINISTRACIÓN','APROBACION', 'NORMAL',   '20261104', '20261109', 'APROBADO',  '20261104',
 N'APROBADO',
 N'Administrative requirements have been satisfactorily verified.',
 N'Processing completed with a favorable outcome.'),

/* 4 - APPROVED */
('76543456', N'María Elena',  N'López',    N'Campos',  N'SECRETARÍA',    'APROBACION', 'NORMAL',   '20261104', '20261111', 'APROBADO',  '20261104',
 N'APROBADO',
 N'The request meets the established requirements for processing.',
 N'Request reviewed and registered correctly.'),

/* 5 - APPROVED */
('77891234', N'Jorge Luis',   N'Torres',   N'Vega',    N'DIRECCIÓN',     'APROBACION', 'URGENTE',  '20261104', '20261115', 'APROBADO',  '20261104',
 N'APROBADO',
 N'The request complies with the applicable institutional regulations.',
 N'Management concluded satisfactorily.'),

/* 6 - APPROVED */
('78912345', N'Elena Patricia',N'Ramos',   N'Flores',  N'ADMINISTRACIÓN','APROBACION', 'NORMAL',   '20261104', '20261112', 'APROBADO',  '20261104',
 N'APROBADO',
 N'The documentation meets all required administrative standards.',
 N'Request evaluated and approved by Administration.'),

/* 7 - OBSERVED */
('70123456', N'Pedro Antonio', N'Sánchez', N'Morales', N'SECRETARÍA',    'EVALUACION', 'URGENTE',  '20261104', '20261106', 'OBSERVADO', '20261104',
 N'OBSERVADO',
 N'The request requires the applicant to correct the documents noted by the Secretary.',
 N'The corresponding observations have been communicated to the applicant.'),

/* 8 - OBSERVED */
('71234567', N'Carlos Alberto',N'Mendoza', N'Rojas',   N'ADMINISTRACIÓN','EVALUACION', 'URGENTE',  '20261104', '20261106', 'OBSERVADO', '20261104',
 N'OBSERVADO',
 N'Additional documentation is required to continue processing the request.',
 N'The applicant must address the noted observations.'),

/* 9 - REJECTED */
('70812345', N'José Luis',    N'Ramírez',  N'Torres',  N'DIRECCIÓN',     'RECHAZO',    'URGENTE',  '20261104', '20261107', 'RECHAZADO', '20261104',
 N'RECHAZADO',
 N'The submitted documentation does not meet the minimum required standards.',
 N'The applicant was notified of the rejection of their request.'),

/* 10 - OBSERVED */
('72345678', N'Miguel Ángel', N'Castillo', N'Díaz',    N'DIRECCIÓN',     'RECEPCION',  'NORMAL',   '20261104', '20261112', 'OBSERVADO', '20261105',
 N'OBSERVADO',
 N'The documentation requires a correction before the request can proceed.',
 N'The applicant must provide the missing documentation.');

INSERT INTO @Gestiones
SELECT
    s.numero_documento,
    N'Responsable Demo',
    N'Responsable',
    N'Demostración',
    CASE n.n % 3
        WHEN 0 THEN N'DIRECCIÓN'
        WHEN 1 THEN N'SECRETARÍA'
        ELSE N'ADMINISTRACIÓN'
    END,
    CASE n.n % 3
        WHEN 0 THEN 'APROBACION'
        WHEN 1 THEN 'EVALUACION'
        ELSE 'RECHAZO'
    END,
    CASE WHEN n.n % 2 = 0 THEN 'NORMAL' ELSE 'URGENTE' END,
    DATEADD(DAY, -n.n, CONVERT(DATE, SYSDATETIME())),
    DATEADD(DAY, 5 - n.n, CONVERT(DATE, SYSDATETIME())),
    CASE n.n % 3
        WHEN 0 THEN 'APROBADO'
        WHEN 1 THEN 'OBSERVADO'
        ELSE 'RECHAZADO'
    END,
    DATEADD(DAY, 1 - n.n, CONVERT(DATE, SYSDATETIME())),
    CASE n.n % 3
        WHEN 0 THEN N'APROBADO'
        WHEN 1 THEN N'OBSERVADO'
        ELSE N'RECHAZADO'
    END,
    N'Registro sintético para demostrar la gestión de solicitudes FUT.',
    N'Registro de demostración; no corresponde a una solicitud real.'
FROM #DemoNumbers n
INNER JOIN dbo.solicitante s
    ON s.numero_documento = CONCAT('800000', RIGHT(CONCAT('00', CONVERT(VARCHAR(2), n.n)), 2))
WHERE n.n <= 25
  AND NOT EXISTS
  (
      SELECT 1
      FROM @Gestiones g
      WHERE g.numero_documento = s.numero_documento
  );

BEGIN TRY
    BEGIN TRANSACTION;

    /* Update already existing management records for those applicants */
    UPDATE g
    SET
        g.nombre_responsable           = CONCAT(v.resp_nombres, N' ', v.resp_paterno, N' ', v.resp_materno),
        g.nombres_responsable          = v.resp_nombres,
        g.apellido_paterno_responsable = v.resp_paterno,
        g.apellido_materno_responsable = v.resp_materno,
        g.id_area_responsable          = a.id_area,
        g.fecha_recepcion              = v.fecha_recepcion,
        g.tipo_gestion                 = v.tipo_gestion,
        g.prioridad                    = v.prioridad,
        g.fecha_limite                 = v.fecha_limite,
        g.estado_gestion               = v.estado_gestion,
        g.fecha_resolucion             = v.fecha_resolucion,
        g.decision                     = v.decision,
        g.fundamento_decision          = v.fundamento,
        g.observaciones                = v.observaciones,
        g.estado                       = 'A',
        g.fecha_actualizacion          = SYSDATETIME(),
        g.fecha_eliminacion            = NULL,
        g.fecha_restauracion           = NULL
    FROM dbo.gestion_tramite_fut g
    INNER JOIN dbo.solicitante s   ON s.id_solicitante = g.id_solicitante
    INNER JOIN @Gestiones v        ON v.numero_documento = s.numero_documento
    INNER JOIN dbo.area a          ON a.nombre = v.area;

    /* Insert management records that do not yet exist */
    INSERT INTO dbo.gestion_tramite_fut
    (
        id_solicitante, nombre_responsable, nombres_responsable,
        apellido_paterno_responsable, apellido_materno_responsable,
        id_area_responsable, fecha_recepcion, tipo_gestion, prioridad,
        fecha_limite, estado_gestion, fecha_resolucion, decision,
        fundamento_decision, observaciones, estado, fecha_registro, fecha_actualizacion
    )
    SELECT
        s.id_solicitante,
        CONCAT(v.resp_nombres, N' ', v.resp_paterno, N' ', v.resp_materno),
        v.resp_nombres, v.resp_paterno, v.resp_materno,
        a.id_area, v.fecha_recepcion, v.tipo_gestion, v.prioridad,
        v.fecha_limite, v.estado_gestion, v.fecha_resolucion, v.decision,
        v.fundamento, v.observaciones, 'A', SYSDATETIME(), SYSDATETIME()
    FROM @Gestiones v
    INNER JOIN dbo.solicitante s ON s.numero_documento = v.numero_documento
    INNER JOIN dbo.area a        ON a.nombre = v.area
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.gestion_tramite_fut g
        WHERE g.id_solicitante = s.id_solicitante
    );

    COMMIT TRANSACTION;
    PRINT '35 FUT management records verified and registered.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/*=============================================================================
  12. FINAL VERIFICATION QUERIES
=============================================================================*/

-- Count by table
SELECT
    (SELECT COUNT(*) FROM dbo.tipo_documento)      AS tipo_documento,
    (SELECT COUNT(*) FROM dbo.ubigeo)              AS ubigeo,
    (SELECT COUNT(*) FROM dbo.area)                AS area,
    (SELECT COUNT(*) FROM dbo.tipo_tramite)        AS tipo_tramite,
    (SELECT COUNT(*) FROM dbo.solicitante)         AS solicitante,
    (SELECT COUNT(*) FROM dbo.tramite_fut)         AS tramite_fut,
    (SELECT COUNT(*) FROM dbo.seguimiento_tramite) AS seguimiento_tramite,
    (SELECT COUNT(*) FROM dbo.respuesta_tramite)   AS respuesta_tramite,
    (SELECT COUNT(*) FROM dbo.gestion_tramite_fut) AS gestion_tramite_fut,
    (SELECT COUNT(*) FROM dbo.usuario)             AS usuario;
GO

-- Distribution of management records by estado_gestion
SELECT estado_gestion, COUNT(*) AS total
FROM dbo.gestion_tramite_fut
WHERE estado = 'A'
GROUP BY estado_gestion
ORDER BY estado_gestion;
GO

-- Full applicant list (same columns as the frontend)
SELECT
    ROW_NUMBER() OVER (ORDER BY s.id_solicitante)                       AS [#],
    td.codigo                                                           AS [DOC TYPE],
    s.numero_documento                                                  AS [DOC NUMBER],
    s.apellido_paterno                                                  AS [PATERNAL LAST NAME],
    s.apellido_materno                                                  AS [MATERNAL LAST NAME],
    s.nombres                                                           AS [FIRST NAMES],
    COALESCE(NULLIF(LTRIM(RTRIM(s.distrito)),     ''), u.distrito)      AS [DISTRICT],
    COALESCE(NULLIF(LTRIM(RTRIM(s.provincia)),    ''), u.provincia)     AS [PROVINCE],
    COALESCE(NULLIF(LTRIM(RTRIM(s.departamento)), ''), u.departamento)  AS [DEPARTMENT],
    s.direccion                                                         AS [ADDRESS],
    s.telefono                                                          AS [PHONE],
    s.correo                                                            AS [EMAIL],
    CASE WHEN s.estado = 'A' THEN 'ACTIVE' ELSE 'INACTIVE' END         AS [STATUS],
    CONVERT(VARCHAR(10), s.fecha_registro,      103)                    AS [REGISTERED AT],
    CONVERT(VARCHAR(10), s.fecha_actualizacion, 103)                    AS [UPDATED AT],
    CONVERT(VARCHAR(10), s.fecha_eliminacion,   103)                    AS [DELETED AT],
    CONVERT(VARCHAR(10), s.fecha_restauracion,  103)                    AS [RESTORED AT]
FROM dbo.solicitante s
INNER JOIN dbo.tipo_documento td ON td.id_tipo_documento = s.id_tipo_documento
LEFT  JOIN dbo.ubigeo u          ON u.id_ubigeo = s.id_ubigeo
ORDER BY s.id_solicitante;
GO

-- Full management record view (same columns as the frontend)
SELECT
    ROW_NUMBER() OVER (ORDER BY g.id_gestion)   AS [N.],
    s.numero_documento                           AS [DOC NUMBER],
    s.apellido_paterno                           AS [PATERNAL LAST NAME],
    s.apellido_materno                           AS [MATERNAL LAST NAME],
    s.nombres                                    AS [FIRST NAMES],
    g.nombre_responsable                         AS [RESPONSIBLE],
    a.nombre                                     AS [RESPONSIBLE AREA],
    g.tipo_gestion                               AS [MANAGEMENT TYPE],
    g.prioridad                                  AS [PRIORITY],
    g.estado_gestion                             AS [STATUS],
    g.fecha_recepcion                            AS [RECEPTION DATE],
    g.fecha_limite                               AS [DEADLINE],
    g.fecha_resolucion                           AS [RESOLUTION DATE],
    g.decision                                   AS [DECISION],
    g.fundamento_decision                        AS [DECISION BASIS],
    g.observaciones                              AS [OBSERVATIONS],
    g.fecha_registro                             AS [REGISTERED AT],
    g.fecha_actualizacion                        AS [UPDATED AT],
    g.fecha_eliminacion                          AS [DELETED AT],
    g.fecha_restauracion                         AS [RESTORED AT]
FROM dbo.gestion_tramite_fut g
INNER JOIN dbo.solicitante s ON s.id_solicitante    = g.id_solicitante
INNER JOIN dbo.area a        ON a.id_area           = g.id_area_responsable
ORDER BY g.id_gestion;
GO

PRINT '=== Script Todo-proyecto-db.sql completed successfully. ===';
DROP TABLE #DemoNumbers;
GO
