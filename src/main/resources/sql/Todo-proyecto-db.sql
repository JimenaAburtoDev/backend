
/*====================================================================
  SISTEMA WEB DE GESTION DE TRAMITES FUT
  INSTITUCION EDUCATIVA N.° 20191 "ALFONSO UGARTE"

  BASE DE DATOS : AlfonsoUgarteDB
  MOTOR         : SQL SERVER
  TABLAS        : 10
  REGISTROS     : 35 POR TABLA
  TOTAL         : 350 REGISTROS

  VERSION MEJORADA
====================================================================*/


/*====================================================================
  1. CREAR Y SELECCIONAR BASE DE DATOS
====================================================================*/

USE master;
GO

IF DB_ID(N'AlfonsoUgarteDB') IS NULL
BEGIN
    CREATE DATABASE AlfonsoUgarteDB;
END;
GO

USE AlfonsoUgarteDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO


/*====================================================================
  2. ELIMINAR TABLAS ANTERIORES
====================================================================*/

IF OBJECT_ID('dbo.respuesta_tramite','U') IS NOT NULL
    DROP TABLE dbo.respuesta_tramite;

IF OBJECT_ID('dbo.seguimiento_tramite','U') IS NOT NULL
    DROP TABLE dbo.seguimiento_tramite;

IF OBJECT_ID('dbo.gestion_tramite_fut','U') IS NOT NULL
    DROP TABLE dbo.gestion_tramite_fut;

IF OBJECT_ID('dbo.tramite_fut','U') IS NOT NULL
    DROP TABLE dbo.tramite_fut;

IF OBJECT_ID('dbo.usuario','U') IS NOT NULL
    DROP TABLE dbo.usuario;

IF OBJECT_ID('dbo.solicitante','U') IS NOT NULL
    DROP TABLE dbo.solicitante;

IF OBJECT_ID('dbo.tipo_tramite','U') IS NOT NULL
    DROP TABLE dbo.tipo_tramite;

IF OBJECT_ID('dbo.area','U') IS NOT NULL
    DROP TABLE dbo.area;

IF OBJECT_ID('dbo.ubigeo','U') IS NOT NULL
    DROP TABLE dbo.ubigeo;

IF OBJECT_ID('dbo.tipo_documento','U') IS NOT NULL
    DROP TABLE dbo.tipo_documento;
GO


/*====================================================================
  3. TABLA TIPO_DOCUMENTO
====================================================================*/

CREATE TABLE dbo.tipo_documento
(
    id_tipo_documento INT IDENTITY(1,1) PRIMARY KEY,
    codigo VARCHAR(10) NOT NULL UNIQUE,
    nombre NVARCHAR(80) NOT NULL,
    estado BIT NOT NULL DEFAULT 1
);
GO


/*====================================================================
  4. TABLA UBIGEO
====================================================================*/

CREATE TABLE dbo.ubigeo
(
    id_ubigeo INT IDENTITY(1,1) PRIMARY KEY,
    codigo VARCHAR(6) NOT NULL,
    departamento NVARCHAR(100) NOT NULL,
    provincia NVARCHAR(100) NOT NULL,
    distrito NVARCHAR(100) NOT NULL,
    estado BIT NOT NULL DEFAULT 1
);
GO


/*====================================================================
  5. TABLA AREA
====================================================================*/

CREATE TABLE dbo.area
(
    id_area INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL UNIQUE,
    descripcion NVARCHAR(250) NOT NULL,
    estado BIT NOT NULL DEFAULT 1
);
GO


/*====================================================================
  6. TABLA TIPO_TRAMITE
  COMPATIBLE CON IMPORTACION EXCEL Y JAVA
====================================================================*/

CREATE TABLE dbo.tipo_tramite
(
    id_tipo_tramite INT IDENTITY(1,1) PRIMARY KEY,

    codigo VARCHAR(20) NULL,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(60) NULL,
    descripcion VARCHAR(250) NULL,
    requisitos VARCHAR(500) NULL,

    plazo_estimado_dias INT NULL,

    requiere_documentos BIT NOT NULL DEFAULT 0,
    vigente_desde DATE NULL,

    estado BIT NOT NULL DEFAULT 1,

    fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT CK_tipo_tramite_plazo
        CHECK(plazo_estimado_dias IS NULL OR plazo_estimado_dias >= 0)
);
GO

/* CODIGO UNICO, PERMITIENDO VARIOS VALORES NULL */

CREATE UNIQUE INDEX UX_tipo_tramite_codigo
ON dbo.tipo_tramite(codigo)
WHERE codigo IS NOT NULL;
GO

/* INDICE PARA BUSCAR POR NOMBRE */

CREATE INDEX IX_tipo_tramite_nombre
ON dbo.tipo_tramite(nombre);
GO

/* INDICE PARA FILTRAR POR ESTADO */

CREATE INDEX IX_tipo_tramite_estado
ON dbo.tipo_tramite(estado);
GO


/*====================================================================
  7. TABLA SOLICITANTE
====================================================================*/

CREATE TABLE dbo.solicitante
(
    id_solicitante INT IDENTITY(1,1) PRIMARY KEY,

    id_tipo_documento INT NOT NULL,
    id_ubigeo INT NOT NULL,

    departamento NVARCHAR(100) NOT NULL,
    provincia NVARCHAR(100) NOT NULL,
    distrito NVARCHAR(100) NOT NULL,

    numero_documento VARCHAR(20) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(100) NOT NULL,
    apellido_materno VARCHAR(100) NOT NULL,

    telefono VARCHAR(20) NOT NULL,
    correo VARCHAR(150) NOT NULL,
    direccion VARCHAR(250) NOT NULL,

    estado CHAR(1) NOT NULL DEFAULT 'A',

    fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT FK_solicitante_documento
        FOREIGN KEY(id_tipo_documento)
        REFERENCES dbo.tipo_documento(id_tipo_documento),

    CONSTRAINT FK_solicitante_ubigeo
        FOREIGN KEY(id_ubigeo)
        REFERENCES dbo.ubigeo(id_ubigeo),

    CONSTRAINT CK_solicitante_estado
        CHECK(estado IN ('A','I'))
);
GO

CREATE INDEX IX_solicitante_documento
ON dbo.solicitante(numero_documento);
GO

CREATE INDEX IX_solicitante_nombre
ON dbo.solicitante(apellido_paterno, apellido_materno, nombres);
GO


/*====================================================================
  8. TABLA TRAMITE_FUT
====================================================================*/

CREATE TABLE dbo.tramite_fut
(
    id_solicitud BIGINT IDENTITY(1,1) PRIMARY KEY,

    id_solicitante INT NOT NULL,
    id_tipo_tramite INT NOT NULL,

    codigo_seguimiento VARCHAR(60) NOT NULL UNIQUE,

    solicito NVARCHAR(500) NOT NULL,
    nombre_completo NVARCHAR(200) NOT NULL,

    dni VARCHAR(20) NOT NULL,
    tipo_documento VARCHAR(10) NOT NULL,
    tipo_solicitante NVARCHAR(100) NOT NULL,

    departamento NVARCHAR(100) NOT NULL,
    numero_depto NVARCHAR(50) NOT NULL,

    telefono_fijo VARCHAR(20) NOT NULL,
    folios INT NOT NULL,

    archivo_nombre NVARCHAR(255) NOT NULL,
    archivo_tipo VARCHAR(150) NOT NULL,
    archivo_tamano BIGINT NOT NULL,

    idempotency_key VARCHAR(80) NOT NULL,

    correo NVARCHAR(150) NOT NULL,
    celular VARCHAR(9) NOT NULL,

    domicilio NVARCHAR(250) NOT NULL,
    distrito NVARCHAR(100) NOT NULL,
    provincia NVARCHAR(100) NOT NULL,

    fundamento NVARCHAR(2000) NOT NULL,
    documentos_adjuntos NVARCHAR(1000) NOT NULL,

    fecha_declarada DATE NOT NULL,
    nota_firma NVARCHAR(500) NOT NULL,

    estado VARCHAR(30) NOT NULL DEFAULT 'RECIBIDO',
    observacion NVARCHAR(2000) NULL,

    fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT FK_tramite_solicitante
        FOREIGN KEY(id_solicitante)
        REFERENCES dbo.solicitante(id_solicitante),

    CONSTRAINT FK_tramite_tipo
        FOREIGN KEY(id_tipo_tramite)
        REFERENCES dbo.tipo_tramite(id_tipo_tramite),

    CONSTRAINT CK_tramite_celular
        CHECK(celular NOT LIKE '%[^0-9]%' AND LEN(celular)=9),

    CONSTRAINT CK_tramite_folios
        CHECK(folios > 0),

    CONSTRAINT CK_tramite_archivo_tamano
        CHECK(archivo_tamano >= 0),

    CONSTRAINT CK_tramite_estado
        CHECK(estado IN
        ('RECIBIDO','EN_REVISION','OBSERVADO','ATENDIDO','RECHAZADO'))
);
GO

CREATE INDEX IX_tramite_fut_estado
ON dbo.tramite_fut(estado);
GO

CREATE INDEX IX_tramite_fut_fecha
ON dbo.tramite_fut(fecha_registro);
GO

CREATE INDEX IX_tramite_fut_solicitante
ON dbo.tramite_fut(id_solicitante);
GO

CREATE INDEX IX_tramite_fut_tipo
ON dbo.tramite_fut(id_tipo_tramite);
GO


/*====================================================================
  9. TABLA SEGUIMIENTO_TRAMITE
====================================================================*/

CREATE TABLE dbo.seguimiento_tramite
(
    id_seguimiento BIGINT IDENTITY(1,1) PRIMARY KEY,

    id_solicitud BIGINT NOT NULL,

    estado_anterior VARCHAR(30) NULL,
    estado_nuevo VARCHAR(30) NOT NULL,

    observacion NVARCHAR(2000) NULL,

    fecha_cambio DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    estado CHAR(1) NOT NULL DEFAULT 'A',

    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT FK_seguimiento_tramite
        FOREIGN KEY(id_solicitud)
        REFERENCES dbo.tramite_fut(id_solicitud),

    CONSTRAINT CK_seguimiento_estado
        CHECK(estado IN ('A','I')),

    CONSTRAINT CK_seguimiento_estado_nuevo
        CHECK(estado_nuevo IN
        ('RECIBIDO','EN_REVISION','OBSERVADO','ATENDIDO','RECHAZADO'))
);
GO

CREATE INDEX IX_seguimiento_solicitud
ON dbo.seguimiento_tramite(id_solicitud);
GO

CREATE INDEX IX_seguimiento_fecha
ON dbo.seguimiento_tramite(fecha_cambio);
GO


/*====================================================================
  10. TABLA GESTION_TRAMITE_FUT
====================================================================*/

CREATE TABLE dbo.gestion_tramite_fut
(
    id_gestion INT IDENTITY(1,1) PRIMARY KEY,

    id_solicitante INT NOT NULL,

    nombre_responsable NVARCHAR(150) NOT NULL,
    nombres_responsable NVARCHAR(100) NOT NULL,
    apellido_paterno_responsable NVARCHAR(100) NOT NULL,
    apellido_materno_responsable NVARCHAR(100) NOT NULL,

    id_area_responsable INT NOT NULL,

    fecha_recepcion DATE NOT NULL,

    tipo_gestion VARCHAR(30) NOT NULL,
    prioridad VARCHAR(15) NOT NULL,

    fecha_limite DATE NOT NULL,

    estado_gestion VARCHAR(20) NOT NULL,

    decision NVARCHAR(500) NOT NULL,
    fundamento_decision NVARCHAR(2000) NOT NULL,

    fecha_resolucion DATE NOT NULL,

    observaciones NVARCHAR(2000) NOT NULL,

    estado CHAR(1) NOT NULL DEFAULT 'A',

    fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT FK_gestion_solicitante
        FOREIGN KEY(id_solicitante)
        REFERENCES dbo.solicitante(id_solicitante),

    CONSTRAINT FK_gestion_area
        FOREIGN KEY(id_area_responsable)
        REFERENCES dbo.area(id_area),

    CONSTRAINT CK_gestion_tipo
        CHECK(tipo_gestion IN
        ('RECEPCION','EVALUACION','DERIVACION',
         'APROBACION','RECHAZO','SUBSANACION')),

    CONSTRAINT CK_gestion_prioridad
        CHECK(prioridad IN ('NORMAL','URGENTE','MUY_URGENTE')),

    CONSTRAINT CK_gestion_estado
        CHECK(estado_gestion IN
        ('PENDIENTE','EN_PROCESO','OBSERVADO','APROBADO','RECHAZADO')),

    CONSTRAINT CK_gestion_estado_registro
        CHECK(estado IN ('A','I'))
);
GO

CREATE INDEX IX_gestion_solicitante
ON dbo.gestion_tramite_fut(id_solicitante);
GO

CREATE INDEX IX_gestion_area
ON dbo.gestion_tramite_fut(id_area_responsable);
GO

CREATE INDEX IX_gestion_estado
ON dbo.gestion_tramite_fut(estado_gestion);
GO


/*====================================================================
  11. TABLA USUARIO
====================================================================*/

CREATE TABLE dbo.usuario
(
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,

    id_rol INT NOT NULL,
    id_area INT NOT NULL,
    id_ubigeo INT NOT NULL,

    nombre_usuario VARCHAR(50) NOT NULL UNIQUE,

    nombres VARCHAR(80) NOT NULL,
    apellido_paterno VARCHAR(60) NOT NULL,
    apellido_materno VARCHAR(60) NOT NULL,

    correo VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,

    fecha_registro DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    estado BIT NOT NULL DEFAULT 1,

    fecha_creacion DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_actualizacion DATETIME2 NULL,
    fecha_eliminacion DATETIME2 NULL,
    fecha_restauracion DATETIME2 NULL,

    CONSTRAINT FK_usuario_area
        FOREIGN KEY(id_area)
        REFERENCES dbo.area(id_area),

    CONSTRAINT FK_usuario_ubigeo
        FOREIGN KEY(id_ubigeo)
        REFERENCES dbo.ubigeo(id_ubigeo)
);
GO

CREATE INDEX IX_usuario_area
ON dbo.usuario(id_area);
GO


/*====================================================================
  12. TABLA RESPUESTA_TRAMITE
====================================================================*/

CREATE TABLE dbo.respuesta_tramite
(
    id_respuesta BIGINT IDENTITY(1,1) PRIMARY KEY,

    id_solicitud BIGINT NOT NULL,
    id_usuario INT NOT NULL,

    respuesta NVARCHAR(2000) NOT NULL,

    fecha_respuesta DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_respuesta_solicitud
        FOREIGN KEY(id_solicitud)
        REFERENCES dbo.tramite_fut(id_solicitud),

    CONSTRAINT FK_respuesta_usuario
        FOREIGN KEY(id_usuario)
        REFERENCES dbo.usuario(id_usuario)
);
GO

CREATE INDEX IX_respuesta_solicitud
ON dbo.respuesta_tramite(id_solicitud);
GO


/*====================================================================
  13. GENERAR NUMEROS DEL 1 AL 35
====================================================================*/

CREATE TABLE #Numeros
(
    N INT PRIMARY KEY
);

;WITH Numeros AS
(
    SELECT 1 AS N

    UNION ALL

    SELECT N + 1
    FROM Numeros
    WHERE N < 35
)
INSERT INTO #Numeros(N)
SELECT N
FROM Numeros
OPTION (MAXRECURSION 35);
GO


/*====================================================================
  14. INSERTAR 35 TIPOS DE DOCUMENTO
====================================================================*/

INSERT INTO dbo.tipo_documento
(codigo,nombre,estado)
SELECT
    CONCAT('TD',RIGHT('000'+CAST(N AS VARCHAR(3)),3)),

    CASE N
        WHEN 1 THEN 'DNI'
        WHEN 2 THEN 'CARNET DE EXTRANJERIA'
        WHEN 3 THEN 'PASAPORTE'
        WHEN 4 THEN 'PARTIDA DE NACIMIENTO'
        WHEN 5 THEN 'DOCUMENTO PROVISIONAL'
        ELSE CONCAT('TIPO DE DOCUMENTO DEMO ',N)
    END,

    1
FROM #Numeros;
GO


/*====================================================================
  15. INSERTAR 35 UBIGEOS
====================================================================*/

INSERT INTO dbo.ubigeo
(codigo,departamento,provincia,distrito,estado)
SELECT
    RIGHT('000000'+CAST(150500+N AS VARCHAR(6)),6),

    'LIMA',
    'CAÑETE',

    CASE N
        WHEN 1 THEN 'SAN VICENTE DE CAÑETE'
        WHEN 2 THEN 'QUILMANA'
        WHEN 3 THEN 'IMPERIAL'
        WHEN 4 THEN 'MALA'
        WHEN 5 THEN 'ASIA'
        WHEN 6 THEN 'CERRO AZUL'
        WHEN 7 THEN 'CHILCA'
        WHEN 8 THEN 'COAYLLO'
        WHEN 9 THEN 'LUNAHUANA'
        WHEN 10 THEN 'NUEVO IMPERIAL'
        ELSE CONCAT('DISTRITO DEMO ',N)
    END,

    1
FROM #Numeros;
GO


/*====================================================================
  16. INSERTAR 35 AREAS
====================================================================*/

INSERT INTO dbo.area
(nombre,descripcion,estado)
SELECT
    CASE N
        WHEN 1 THEN 'DIRECCION'
        WHEN 2 THEN 'SECRETARIA'
        WHEN 3 THEN 'ADMINISTRACION'
        WHEN 4 THEN 'MESA DE PARTES'
        WHEN 5 THEN 'ARCHIVO'
        ELSE CONCAT('AREA DEMO ',N)
    END,

    CONCAT('Area institucional de demostracion numero ',N),

    1
FROM #Numeros;
GO


/*====================================================================
  17. INSERTAR 35 TIPOS DE TRAMITE
====================================================================*/

INSERT INTO dbo.tipo_tramite
(
    codigo,
    nombre,
    categoria,
    descripcion,
    requisitos,
    plazo_estimado_dias,
    requiere_documentos,
    vigente_desde,
    estado
)
SELECT
    CONCAT('TR-',RIGHT('000'+CAST(N AS VARCHAR(3)),3)),

    CASE N
        WHEN 1 THEN 'SOLICITUD DE VACANTES'
        WHEN 2 THEN 'TRASLADO DE MATRICULA'
        WHEN 3 THEN 'CONSTANCIA DE ESTUDIOS'
        WHEN 4 THEN 'CERTIFICADO DE ESTUDIOS'
        WHEN 5 THEN 'RECTIFICACION DE DATOS'
        WHEN 6 THEN 'JUSTIFICACION DE INASISTENCIA'
        WHEN 7 THEN 'SOLICITUD DE PERMISO'
        WHEN 8 THEN 'SOLICITUD DE INFORMACION'
        WHEN 9 THEN 'CONSTANCIA DE MATRICULA'
        WHEN 10 THEN 'RECORD DE NOTAS'
        ELSE CONCAT('TRAMITE INSTITUCIONAL DEMO ',N)
    END,

    'GESTION ESCOLAR',

    CONCAT('Descripcion del tramite institucional numero ',N),

    'DNI Y SOLICITUD FIRMADA',

    5,

    1,

    '2026-01-01',

    1
FROM #Numeros;
GO


/*====================================================================
  18. INSERTAR 35 SOLICITANTES
====================================================================*/

INSERT INTO dbo.solicitante
(
    id_tipo_documento,
    id_ubigeo,
    departamento,
    provincia,
    distrito,
    numero_documento,
    nombres,
    apellido_paterno,
    apellido_materno,
    telefono,
    correo,
    direccion,
    estado
)
SELECT
    1,
    N,
    'LIMA',
    'CAÑETE',

    (SELECT distrito
     FROM dbo.ubigeo
     WHERE id_ubigeo=N),

    CAST(70000000+N AS VARCHAR(20)),

    CONCAT('SOLICITANTE ',N),

    'APELLIDO PATERNO',
    'APELLIDO MATERNO',

    '900000000',

    CONCAT('solicitante',N,'@example.com'),

    CONCAT('AVENIDA PRINCIPAL NUMERO ',N),

    'A'
FROM #Numeros;
GO


/*====================================================================
  19. INSERTAR 35 TRAMITES FUT
====================================================================*/

INSERT INTO dbo.tramite_fut
(
    id_solicitante,
    id_tipo_tramite,
    codigo_seguimiento,
    solicito,
    nombre_completo,
    dni,
    tipo_documento,
    tipo_solicitante,
    departamento,
    numero_depto,
    telefono_fijo,
    folios,
    archivo_nombre,
    archivo_tipo,
    archivo_tamano,
    idempotency_key,
    correo,
    celular,
    domicilio,
    distrito,
    provincia,
    fundamento,
    documentos_adjuntos,
    fecha_declarada,
    nota_firma,
    estado,
    observacion
)
SELECT
    N,
    N,

    CONCAT('FUT-2026-',RIGHT('0000'+CAST(N AS VARCHAR(4)),4)),

    (SELECT nombre
     FROM dbo.tipo_tramite
     WHERE id_tipo_tramite=N),

    CONCAT('SOLICITANTE ',N,' APELLIDO PATERNO APELLIDO MATERNO'),

    CAST(70000000+N AS VARCHAR(20)),

    'DNI',

    'PADRE DE FAMILIA',

    'LIMA',

    'S/N',

    '012345678',

    1,

    CONCAT('documento_',N,'.pdf'),

    'application/pdf',

    1024,

    CONCAT('IDEMPOTENCY-',N),

    CONCAT('solicitante',N,'@example.com'),

    '900000000',

    CONCAT('AVENIDA PRINCIPAL NUMERO ',N),

    (SELECT distrito
     FROM dbo.ubigeo
     WHERE id_ubigeo=N),

    'CAÑETE',

    'Solicitud presentada para evaluacion institucional.',

    'DNI Y SOLICITUD FIRMADA',

    DATEADD(DAY,-N,CAST(GETDATE() AS DATE)),

    'FIRMA REGISTRADA',

    CASE
        WHEN N=1 THEN 'RECIBIDO'
        WHEN N=2 THEN 'EN_REVISION'
        WHEN N=3 THEN 'OBSERVADO'
        WHEN N=4 THEN 'ATENDIDO'
        WHEN N=5 THEN 'RECHAZADO'
        ELSE 'RECIBIDO'
    END,

    'Registro de demostracion del sistema FUT.'
FROM #Numeros;
GO


/*====================================================================
  20. INSERTAR 35 SEGUIMIENTOS
====================================================================*/

INSERT INTO dbo.seguimiento_tramite
(
    id_solicitud,
    estado_anterior,
    estado_nuevo,
    observacion,
    estado
)
SELECT
    N,

    'RECIBIDO',

    CASE
        WHEN N=1 THEN 'RECIBIDO'
        WHEN N=2 THEN 'EN_REVISION'
        WHEN N=3 THEN 'OBSERVADO'
        WHEN N=4 THEN 'ATENDIDO'
        WHEN N=5 THEN 'RECHAZADO'
        ELSE 'EN_REVISION'
    END,

    CONCAT(
        'Seguimiento del tramite numero ',
        N,
        ' registrado para revision.'
    ),

    'A'
FROM #Numeros;
GO


/*====================================================================
  21. INSERTAR 35 USUARIOS
====================================================================*/

INSERT INTO dbo.usuario
(
    id_rol,
    id_area,
    id_ubigeo,
    nombre_usuario,
    nombres,
    apellido_paterno,
    apellido_materno,
    correo,
    password_hash,
    estado
)
SELECT
    3,

    N,

    N,

    CONCAT('usuario.prueba',N),

    CONCAT('USUARIO ',N),

    'APELLIDO PATERNO',

    'APELLIDO MATERNO',

    CONCAT('usuario',N,'@ie20191.edu.pe'),

    'HASH_DEMO_NO_VALIDO_PARA_LOGIN',

    1
FROM #Numeros;
GO


/*====================================================================
  22. INSERTAR 35 RESPUESTAS
====================================================================*/

INSERT INTO dbo.respuesta_tramite
(
    id_solicitud,
    id_usuario,
    respuesta
)
SELECT
    N,
    N,

    CONCAT(
        'La solicitud numero ',
        N,
        ' fue recibida y sera evaluada por la institucion.'
    )
FROM #Numeros;
GO


/*====================================================================
  23. INSERTAR 35 GESTIONES
====================================================================*/

INSERT INTO dbo.gestion_tramite_fut
(
    id_solicitante,
    nombre_responsable,
    nombres_responsable,
    apellido_paterno_responsable,
    apellido_materno_responsable,
    id_area_responsable,
    fecha_recepcion,
    tipo_gestion,
    prioridad,
    fecha_limite,
    estado_gestion,
    decision,
    fundamento_decision,
    fecha_resolucion,
    observaciones,
    estado
)
SELECT
    N,

    CONCAT('RESPONSABLE DEMO ',N),

    CONCAT('RESPONSABLE ',N),

    'APELLIDO PATERNO',

    'APELLIDO MATERNO',

    N,

    CAST(GETDATE() AS DATE),

    'EVALUACION',

    'NORMAL',

    DATEADD(DAY,5,CAST(GETDATE() AS DATE)),

    'EN_PROCESO',

    'SOLICITUD EN EVALUACION',

    'La solicitud se encuentra en revision administrativa.',

    CAST(GETDATE() AS DATE),

    'Gestion registrada para demostracion del sistema FUT.',

    'A'
FROM #Numeros;
GO


/*====================================================================
  24. INDICES ADICIONALES PARA CONSULTAS
====================================================================*/

CREATE INDEX IX_ubigeo_distrito
ON dbo.ubigeo(distrito);
GO

CREATE INDEX IX_tipo_documento_nombre
ON dbo.tipo_documento(nombre);
GO

CREATE INDEX IX_tramite_codigo_seguimiento
ON dbo.tramite_fut(codigo_seguimiento);
GO

CREATE INDEX IX_tramite_fecha_estado
ON dbo.tramite_fut(fecha_registro,estado);
GO


/*====================================================================
  25. VERIFICAR CANTIDAD DE REGISTROS POR TABLA
====================================================================*/

SELECT 'tipo_documento' AS tabla, COUNT(*) AS total
FROM dbo.tipo_documento

UNION ALL
SELECT 'ubigeo', COUNT(*) FROM dbo.ubigeo

UNION ALL
SELECT 'area', COUNT(*) FROM dbo.area

UNION ALL
SELECT 'tipo_tramite', COUNT(*) FROM dbo.tipo_tramite

UNION ALL
SELECT 'solicitante', COUNT(*) FROM dbo.solicitante

UNION ALL
SELECT 'tramite_fut', COUNT(*) FROM dbo.tramite_fut

UNION ALL
SELECT 'seguimiento_tramite', COUNT(*) FROM dbo.seguimiento_tramite

UNION ALL
SELECT 'usuario', COUNT(*) FROM dbo.usuario

UNION ALL
SELECT 'respuesta_tramite', COUNT(*) FROM dbo.respuesta_tramite

UNION ALL
SELECT 'gestion_tramite_fut', COUNT(*) FROM dbo.gestion_tramite_fut

ORDER BY tabla;
GO


/*====================================================================
  26. CONSULTAR LOS REGISTROS DE CADA TABLA
====================================================================*/

SELECT * FROM dbo.tipo_documento;
SELECT * FROM dbo.ubigeo;
SELECT * FROM dbo.area;
SELECT * FROM dbo.tipo_tramite;
SELECT * FROM dbo.solicitante;
SELECT * FROM dbo.tramite_fut;
SELECT * FROM dbo.seguimiento_tramite;
SELECT * FROM dbo.usuario;
SELECT * FROM dbo.respuesta_tramite;
SELECT * FROM dbo.gestion_tramite_fut;
GO


/*====================================================================
  27. VERIFICAR TOTAL GENERAL
====================================================================*/

SELECT
    DB_NAME() AS base_datos,
    'SCRIPT EJECUTADO' AS resultado,
    GETDATE() AS fecha_ejecucion;
GO

SELECT
    SUM(total) AS total_registros
FROM
(
    SELECT COUNT(*) AS total FROM dbo.tipo_documento
    UNION ALL SELECT COUNT(*) FROM dbo.ubigeo
    UNION ALL SELECT COUNT(*) FROM dbo.area
    UNION ALL SELECT COUNT(*) FROM dbo.tipo_tramite
    UNION ALL SELECT COUNT(*) FROM dbo.solicitante
    UNION ALL SELECT COUNT(*) FROM dbo.tramite_fut
    UNION ALL SELECT COUNT(*) FROM dbo.seguimiento_tramite
    UNION ALL SELECT COUNT(*) FROM dbo.usuario
    UNION ALL SELECT COUNT(*) FROM dbo.respuesta_tramite
    UNION ALL SELECT COUNT(*) FROM dbo.gestion_tramite_fut
) AS totales;
GO


/*====================================================================
  28. ELIMINAR TABLA TEMPORAL
====================================================================*/

DROP TABLE #Numeros;
GO

PRINT 'BASE DE DATOS ALFONSOUGARTEBD CREADA CORRECTAMENTE';
PRINT '10 TABLAS CREADAS';
PRINT '35 REGISTROS POR TABLA';
PRINT '350 REGISTROS EN TOTAL';
GO
