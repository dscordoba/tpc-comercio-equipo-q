CREATE DATABASE COMERCIO_DB;
GO

USE COMERCIO_DB;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- CREAR TABLA MARCAS
CREATE TABLE dbo.MARCAS (
    Id              INT IDENTITY(1,1)   NOT NULL,
    Descripcion     VARCHAR(100)        NOT NULL,
    Activo          BIT                 NOT NULL        DEFAULT 1, -- 1 = Activo, 0 = Inactivo
    
    CONSTRAINT PK_MARCAS                PRIMARY KEY (Id)
);
GO

-- CREAR TABLA CLIENTES
CREATE TABLE dbo.CLIENTES (
    Id          INT IDENTITY(1,1)   NOT NULL,
    Nombre      VARCHAR(100)        NOT NULL,
    Apellido    VARCHAR(100)        NOT NULL,
    Dni         VARCHAR(20)         NOT NULL UNIQUE,
    Email       VARCHAR(150)        NOT NULL UNIQUE,
    Activo      BIT                 NOT NULL        DEFAULT 1,

    CONSTRAINT PK_CLIENTES          PRIMARY KEY (Id)
);
GO

-- STORE PROCEDURE TABLA CLIENTES
CREATE PROCEDURE listarClientes as
SELECT Id, Nombre, Apellido, Dni, Email, Activo FROM CLIENTES
GO

-- CREAR TABLA USUARIOS
CREATE TABLE dbo.USUARIOS (
    Id                  INT IDENTITY(1,1)   NOT NULL,
    Nombre              VARCHAR(100)        NOT NULL,
    Apellido            VARCHAR(100)        NOT NULL,
    Dni                 VARCHAR(20)         NOT NULL UNIQUE,
    Email               VARCHAR(150)        NOT NULL UNIQUE,
    Activo              BIT                 NOT NULL            DEFAULT 1,
    NombreUsuario       VARCHAR(50)         NOT NULL UNIQUE,
    Contraseña          VARCHAR(100)        NOT NULL,
    Perfil              INT                 NOT NULL            DEFAULT 0,

    CONSTRAINT PK_USUARIOS                  PRIMARY KEY (Id)
);
GO

-- CREAR TABLA CATEGORIAS
CREATE TABLE dbo.CATEGORIAS (
    Id          INT IDENTITY(1,1)   NOT NULL,
    Descripcion VARCHAR(100)        NOT NULL,
    Activo      BIT                 NOT NULL    DEFAULT 1, 
    
    CONSTRAINT PK_CATEGORIAS        PRIMARY KEY (Id)
);
GO

CREATE PROCEDURE dbo.ListarCategorias
AS
BEGIN
    SET NOCOUNT ON;
    SELECT id, Descripcion, Activo
    FROM dbo.CATEGORIAS
    WHERE Activo = 1
    ORDER BY Descripcion;
END
GO

-- CREAR TABLA PROVEEDORES
CREATE TABLE dbo.PROVEEDORES (
    Id      INT IDENTITY(1, 1)      NOT NULL,
    RazonSocial VARCHAR(50)         NOT NULL,
    Cuit VARCHAR(15)                NOT NULL UNIQUE,
    Email VARCHAR(150)              NOT NULL UNIQUE,
    Telefono VARCHAR(16)            NOT NULL,
    Activo BIT                      NOT NULL            DEFAULT 1,
    CONSTRAINT PK_PROVEEDORES       PRIMARY KEY (Id)
);
GO

CREATE PROCEDURE listarProveedores AS
SELECT Id, RazonSocial, Cuit, Email, Telefono, Activo FROM PROVEEDORES
GO

-- CREAR TABLA PRODUCTOS 
CREATE TABLE dbo.PRODUCTOS (
    Id                  INT IDENTITY(1,1)   NOT NULL,
    CodigoProducto      VARCHAR(50)         NOT NULL UNIQUE,
    Nombre              VARCHAR(100)        NOT NULL,
    Descripcion         VARCHAR(250)        NULL,
    PrecioCompraActual  DECIMAL(18, 2)      NOT NULL        DEFAULT 0,
    PorcentajeGanancia  DECIMAL(5, 2)       NOT NULL        DEFAULT 0, 
    StockActual         INT                 NOT NULL        DEFAULT 0,
    StockMinimo         INT                 NOT NULL        DEFAULT 0,
    IdMarca             INT                 NOT NULL,
    IdCategoria         INT                 NOT NULL,
    Activo              BIT                 NOT NULL        DEFAULT 1,

    CONSTRAINT PK_PRODUCTOS             PRIMARY KEY (Id),
    CONSTRAINT FK_PRODUCTOS_MARCAS      FOREIGN KEY (IdMarca)       REFERENCES dbo.MARCAS(Id),
    CONSTRAINT FK_PRODUCTOS_CATEGORIAS  FOREIGN KEY (IdCategoria)   REFERENCES dbo.CATEGORIAS(Id)
);
GO

-- CREAR TABLA VENTAS
CREATE TABLE dbo.VENTAS (
    Id                  INT IDENTITY(1, 1)      NOT NULL,
    NumeroFactura       VARCHAR(50)             NOT NULL,
    Fecha               DATETIME                NOT NULL        DEFAULT GETDATE(),
    IdCliente           INT                     NOT NULL,
    IdUsuario           INT                     NOT NULL,
    TotalFinal          DECIMAL(18, 2)          NOT NULL,

    CONSTRAINT PK_VENTAS            PRIMARY KEY (Id),
    CONSTRAINT FK_VENTAS_CLIENTES   FOREIGN KEY (IdCliente)     REFERENCES dbo.CLIENTES(Id),
    CONSTRAINT FK_VENTAS_USUARIOS   FOREIGN KEY (IdUsuario)     REFERENCES dbo.USUARIOS(Id)
);
GO

-- CREAR TABLA DE DETALLE_VENTAS
CREATE TABLE dbo.DETALLE_VENTAS (
    Id              INT IDENTITY(1, 1)      NOT NULL,
    IdVenta         INT                     NOT NULL,
    IdProducto      INT                     NOT NULL,
    Cantidad        INT                     NOT NULL,
    PrecioUnitario  DECIMAL(18, 2)          NOT NULL,

    CONSTRAINT PK_DETALLE_VENTAS            PRIMARY KEY(Id),
    CONSTRAINT FK_DETALLE_VENTAS_VENTAS     FOREIGN KEY(IdVenta)        REFERENCES dbo.VENTAS(id),
    CONSTRAINT FK_DETALLE_VENTAS_PRODUCTOS  FOREIGN KEY(IdProducto)     REFERENCES dbo.PRODUCTOS(Id)
);
GO

CREATE PROCEDURE dbo.sp_ObtenerProximoNumeroFactura
AS
BEGIN
    DECLARE @UltimoNumero INT;

    SELECT @UltimoNumero = ISNULL(MAX(TRY_CAST(NumeroFactura AS INT)), 0)
    FROM dbo.VENTAS;

    SELECT RIGHT('00000000' + CAST(@UltimoNumero + 1 AS VARCHAR(20)), 8) AS ProximoNumero;
END
GO

CREATE PROCEDURE dbo.sp_InsertarVenta
    @NumeroFactura      VARCHAR(50),
    @Fecha              DATETIME,
    @IdCliente          INT,
    @IdUsuario          INT,
    @TotalFinal         DECIMAL(18, 2)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.VENTAS (NumeroFactura, Fecha, IdCliente, IdUsuario, TotalFinal)
    VALUES (@NumeroFactura, @Fecha, @IdCliente, @IdUsuario, @TotalFinal);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdVenta;
END
GO

CREATE PROCEDURE dbo.sp_AgregarLineaVenta
    @IdVenta        INT,
    @IdProducto     INT,
    @Cantidad       INT,
    @PrecioUnitario DECIMAL(18, 2)
AS
BEGIN
    INSERT INTO dbo.DETALLE_VENTAS(IdVenta, IdProducto, Cantidad, PrecioUnitario)
    VALUES(@IdVenta, @IdProducto, @Cantidad, @PrecioUnitario);

    UPDATE dbo.PRODUCTOS
    SET StockActual = StockActual - @Cantidad
    WHERE Id = @IdProducto;
END
GO

-- CREAR TABLA PARA ASOCIAR PRODUCTOS_PROVEEDORES
CREATE TABLE dbo.PRODUCTOS_PROVEEDORES (
    IdProducto      INT     NOT NULL,
    IdProveedor     INT     NOT NULL,

    CONSTRAINT PK_PRODUCTOS_PROVEEDORES             PRIMARY KEY (IdProducto, IdProveedor),
    CONSTRAINT FK_PRODUCTOS_PROVEEDORES_PRODUCTO    FOREIGN KEY (IdProducto)    REFERENCES dbo.PRODUCTOS(Id),
    CONSTRAINT FK_PRODUCTOS_PROVEEDORES_PROVEEDOR   FOREIGN KEY (IdProveedor)   REFERENCES dbo.PROVEEDORES(Id)
);
GO

-- STORE PROCEDURE TABLA PRODUCTOS - MARCAS - CATEGORIAS
CREATE PROCEDURE dbo.listarProductos
AS
BEGIN
    SELECT  
        P.Id, 
        P.CodigoProducto, 
        P.Nombre, 
        P.Descripcion, 
        P.StockActual, 
        P.StockMinimo, 
        P.PorcentajeGanancia, 
        P.PrecioCompraActual, 
        P.Activo,
        M.Id AS IdMarca, 
        M.Descripcion AS MarcaDescripcion,
        C.Id AS IdCategoria, 
        C.Descripcion AS CategoriaDescripcion
    FROM dbo.PRODUCTOS P
    INNER JOIN dbo.MARCAS M 
        ON P.IdMarca = M.Id
    INNER JOIN dbo.CATEGORIAS C 
        ON P.IdCategoria = C.Id;
END
GO

-- SP PARA LISTAR PROVEEDORES DE UN PRODUCTO
CREATE PROCEDURE dbo.listarProveedoresPorProducto
    @IdProducto INT
AS
BEGIN
    SELECT 
        PR.Id, 
        PR.RazonSocial, 
        PR.Cuit, 
        PR.Email, 
        PR.Telefono, 
        PR.Activo
    FROM dbo.PROVEEDORES PR
    INNER JOIN dbo.PRODUCTOS_PROVEEDORES PP 
        ON PR.Id = PP.IdProveedor
    WHERE PP.IdProducto = @IdProducto;
END
GO

-- CREAR TABLA COMPRAS
CREATE TABLE dbo.COMPRAS (
    Id              INT IDENTITY(1,1)   NOT NULL,
    NumeroFactura   VARCHAR(50)         NOT NULL,
    Fecha           DATETIME            NOT NULL    DEFAULT GETDATE(),
    IdProveedor     INT                 NOT NULL,

    CONSTRAINT PK_COMPRAS                       PRIMARY KEY (Id),
    CONSTRAINT FK_COMPRAS_PROVEEDORES           FOREIGN KEY (IdProveedor) REFERENCES dbo.PROVEEDORES(Id),
    CONSTRAINT UQ_COMPRAS_PROVEEDOR_FACTURA     UNIQUE (IdProveedor, NumeroFactura)
);
GO

-- CREAR TABLA DETALLE_COMPRAS
CREATE TABLE dbo.DETALLE_COMPRAS (
    Id              INT IDENTITY(1,1)   NOT NULL,
    IdCompra        INT                 NOT NULL,
    IdProducto      INT                 NOT NULL,
    Cantidad        INT                 NOT NULL,
    PrecioCompra    DECIMAL(18, 2)      NOT NULL,

    CONSTRAINT PK_DETALLE_COMPRAS               PRIMARY KEY (Id),
    CONSTRAINT FK_DETALLE_COMPRAS_COMPRAS      FOREIGN KEY (IdCompra)   REFERENCES dbo.COMPRAS(Id),
    CONSTRAINT FK_DETALLE_COMPRAS_PRODUCTOS    FOREIGN KEY (IdProducto) REFERENCES dbo.PRODUCTOS(Id)
);
GO

DROP PROCEDURE IF EXISTS dbo.sp_AgregarLineaCompra;
GO

CREATE PROCEDURE dbo.sp_AgregarLineaCompra
    @IdCompra       INT,
    @IdProducto     INT,
    @IdProveedor    INT,
    @Cantidad       INT,
    @PrecioCompra   DECIMAL(18, 2)
AS
BEGIN
    INSERT INTO dbo.DETALLE_COMPRAS (IdCompra, IdProducto, Cantidad, PrecioCompra)
    VALUES (@IdCompra, @IdProducto, @Cantidad, @PrecioCompra)

    UPDATE dbo.PRODUCTOS
    SET StockActual = StockActual + @Cantidad,
        PrecioCompraActual = (SELECT MAX(PrecioCompra) FROM dbo.DETALLE_COMPRAS WHERE IdCompra = @IdCompra AND IdProducto = @IdProducto)
    WHERE Id = @IdProducto

    IF NOT EXISTS (SELECT 1 FROM dbo.PRODUCTOS_PROVEEDORES
                   WHERE IdProducto = @IdProducto AND IdProveedor = @IdProveedor)
        INSERT INTO dbo.PRODUCTOS_PROVEEDORES (IdProducto, IdProveedor)
        VALUES (@IdProducto, @IdProveedor)
END
GO

-- STORE PROCEDURE PARA INSERTAR UNA COMPRA
CREATE PROCEDURE dbo.sp_InsertarCompra
    @NumeroFactura  VARCHAR(50),
    @Fecha          DATETIME,
    @IdProveedor    INT
AS
BEGIN
    INSERT INTO dbo.COMPRAS (NumeroFactura, Fecha, IdProveedor)
    VALUES (@NumeroFactura, @Fecha, @IdProveedor);

    SELECT MAX(Id) AS IdCompra FROM dbo.COMPRAS;
END
GO


-- =========================================================================
-- INSERTS DE DATOS DE PRUEBA
-- =========================================================================

-- INSERT TABLA MARCAS
INSERT INTO dbo.MARCAS (Descripcion, Activo) VALUES 
    ('Samsung', 1), 
    ('Philips', 1), 
    ('Logitech', 1), 
    ('Sony', 1),
    ('LG', 1),
    ('Whirlpool', 1),
    ('HP', 1),
    ('Motorola', 0);
GO

-- INSERT TABLA CATEGORIAS
INSERT INTO dbo.CATEGORIAS (Descripcion, Activo) VALUES 
    ('Electrodomésticos', 1), 
    ('Tecnología', 1),
    ('Audio y Video', 1),
    ('Periféricos', 1),
    ('Climatización', 0);
GO

-- INSERT TABLA CLIENTES (Con apellidos repetidos para pruebas de filtro)
INSERT INTO dbo.CLIENTES (Nombre, Apellido, Dni, Email, Activo) VALUES 
    ('Juan', 'Perez', '35123456', 'juan.perez@email.com', 1),
    ('Maria', 'Perez', '36234567', 'maria.perez@email.com', 1),
    ('Carlos', 'Perez', '28345678', 'carlos.perez@email.com', 1),
    ('Ana', 'Perez', '40456789', 'ana.perez@email.com', 0),
    ('Lucia', 'Gomez', '32567890', 'lucia.gomez@email.com', 1),
    ('Roberto', 'Gomez', '29678901', 'roberto.gomez@email.com', 1),
    ('Sofia', 'Martinez', '38789012', 'sofia.martinez@email.com', 1),
    ('Diego', 'Rodriguez', '31890123', 'diego.rodriguez@email.com', 0);
GO

-- INSERT TABLA USUARIOS (Admin, Vendedores y Sin Asignar con email como usuario)
INSERT INTO dbo.USUARIOS (Nombre, Apellido, Dni, Email, Activo, NombreUsuario, Contraseña, Perfil) VALUES 
    ('Admin', 'Sistema', '10000001', 'admin@comercio.com', 1, 'admin', '1234', 1),
    ('Vera', 'Vendedora', '10000002', 'vera@comercio.com', 1, 'vende1', '1234', 2),
    ('Lucas', 'Vendedor', '10000003', 'lucas@comercio.com', 1, 'vende2', '1234', 2),
    ('Marta', 'Vendedora', '10000004', 'marta@comercio.com', 0, 'vende3', '1234', 2),
    ('Julian', 'Nuevo', '10000005', 'jnuevo@comercio.com', 1, 'jnuevo@comercio.com', '1234', 0),
    ('Camila', 'Pendiente', '10000006', 'cpendiente@comercio.com', 1, 'cpendiente@comercio.com', '1234', 0),
    ('Esteban', 'Inactivo', '10000007', 'einactivo@comercio.com', 0, 'einactivo@comercio.com', '1234', 0);
GO

-- INSERT TABLA PROVEEDORES (Ampliado)
INSERT INTO dbo.PROVEEDORES (RazonSocial, Cuit, Email, Telefono, Activo) VALUES 
    ('Distribuidora Argentina S.A.', '30712345678', 'contacto@distribuidoraarg.com', '1144445555', 1),
    ('Tecnologia y Servicios S.R.L.', '30689876543', 'ventas@tecnologiaservicios.com', '1155556666', 1),
    ('Logistica del Sur S.A.', '30554433221', 'info@logisticadelsur.com.ar', '1122223333', 0),
    ('ElectroMayorista Norte S.A.', '30709871234', 'pedidos@electromayoristanorte.com', '1147891234', 1),
    ('Importadora Digital S.R.L.', '30714569872', 'comercial@importadoradigital.com.ar', '1152348765', 1),
    ('Insumos Informaticos Oeste S.A.', '30691122335', 'ventas@insumosoeste.com', '1146543210', 1),
    ('Hogar & Confort Distribuciones', '30718899009', 'contacto@hogarconfort.com.ar', '1143216789', 1),
    ('Global Tech Supplies S.A.', '30654321987', 'soporte@globaltech.com', '1159876543', 0);
GO

-- INSERT TABLA PRODUCTOS (Ampliado con variedad de marcas, categorías y stocks)
INSERT INTO dbo.PRODUCTOS (
    CodigoProducto, Nombre, Descripcion, PrecioCompraActual, PorcentajeGanancia, 
    StockActual, StockMinimo, IdMarca, IdCategoria, Activo
) VALUES
    ('SAM-TV50', 'Smart TV 50" 4K UHD', 'Televisor LED 50 pulgadas resolución 4K con HDR', 500000.00, 35.00, 15, 5, 1, 3, 1),
    ('PHI-CAF01', 'Cafetera Express Automática', 'Cafetera con espumador de leche integrado 15 bares', 180000.00, 40.00, 10, 3, 2, 1, 1),
    ('LOG-G502', 'Mouse Gamer G502 Hero', 'Mouse óptico con cable, sensor 25K DPI, 11 botones', 85000.00, 50.00, 25, 10, 3, 4, 1),
    ('SON-WH1000', 'Auriculares Sony WH-1000XM5', 'Auriculares inalámbricos con cancelación de ruido', 420000.00, 30.00, 12, 4, 4, 3, 1),
    ('LG-MON27', 'Monitor Gamer LG UltraGear 27"', 'Monitor IPS 144Hz 1ms Full HD FreeSync', 310000.00, 32.00, 8, 3, 5, 2, 1),
    ('WHI-HEL350', 'Heladera No Frost 350L', 'Heladera con freezer superior acero inoxidable', 750000.00, 28.00, 4, 2, 6, 1, 1),
    ('HP-NB15', 'Notebook HP Pavilion 15"', 'Intel Core i5, 16GB RAM, 512GB SSD, Windows 11', 820000.00, 25.00, 6, 2, 7, 2, 1),
    ('LOG-K380', 'Teclado Inalámbrico Logitech K380', 'Teclado Bluetooth compacto multidispositivo', 45000.00, 45.00, 30, 8, 3, 4, 1),
    ('SAM-A55', 'Smartphone Samsung Galaxy A55', '128GB almacenamiento, 8GB RAM, cámara triple 50MP', 480000.00, 30.00, 14, 5, 1, 2, 1),
    ('PHI-AIR02', 'Freidora de Aire Philips Essential', 'Capacidad 4.1L tecnología Rapid Air digital', 165000.00, 38.00, 2, 5, 2, 1, 1),
    ('SON-SOUNDBAR', 'Barra de Sonido Sony HT-S40R', 'Sistema Home Cinema 5.1 canales 600W Bluetooth', 390000.00, 35.00, 5, 2, 4, 3, 1),
    ('WHI-LAV08', 'Lavarropas Automático 8kg', 'Carga frontal 1200 RPM inverter blanco', 610000.00, 30.00, 3, 2, 6, 1, 1),
    ('HP-IMP2775', 'Impresora Multifunción HP DeskJet', 'Impresora inalámbrica tinta color Wi-Fi', 95000.00, 40.00, 9, 4, 7, 4, 1),
    ('LG-TV55', 'Smart TV LG OLED 55"', 'Televisor OLED 4K procesador AI webOS', 1100000.00, 25.00, 3, 2, 5, 3, 1),
    ('MOT-G84', 'Smartphone Motorola Moto G84', '256GB almacenamiento, pantalla pOLED 120Hz (Discontinuado)', 320000.00, 30.00, 0, 2, 8, 2, 0);
GO

-- INSERT TABLA PRODUCTOS_PROVEEDORES
INSERT INTO dbo.PRODUCTOS_PROVEEDORES (IdProducto, IdProveedor) VALUES 
   -- (1, 1),  --(1, 2),  --(1, 4),
   --(2, 1),  -- (2, 4),
        (2, 7),
    --(3, 2),  -- (3, 3), -- (3, 6),    (4, 1),     (4, 2), 
    --(4, 5),    (5, 2),
    -- (5, 5), (5, 6),
   -- (6, 4),
    (6, 7),
    (7, 2), 
    --(7, 5), (7, 6),
    (8, 2), 
    --(8, 6),
    (9, 1),
    -- (9, 5),
    --(10, 4), 
    (10, 7),
    (11, 1),
    -- (11, 4),    (12, 4), 
    (12, 7),
    --(13, 6), 
    (13, 8),
    (14, 1), 
    --(14, 4), (14, 5),
   -- (15, 5),
    (15, 8);
GO

-- INSERT TABLA COMPRAS 
INSERT INTO dbo.COMPRAS (NumeroFactura, Fecha, IdProveedor) VALUES 
    ('FA00123A', DATEADD(DAY, -25, GETDATE()), 1),
    ('FCA98765', DATEADD(DAY, -20, GETDATE()), 2),
    ('A00045B1', DATEADD(DAY, -15, GETDATE()), 4),
    ('IMP2025X', DATEADD(DAY, -10, GETDATE()), 5),
    ('INSI0089', DATEADD(DAY, -7, GETDATE()), 6),
    ('HC778899', DATEADD(DAY, -3, GETDATE()), 7);
GO

-- INSERT TABLA DETALLE_COMPRAS
INSERT INTO dbo.DETALLE_COMPRAS (IdCompra, IdProducto, Cantidad, PrecioCompra) VALUES 
    (1, 1, 10, 500000.00),
    (1, 9, 15, 480000.00),
    (2, 3, 25, 85000.00),
    (2, 8, 30, 45000.00),
    (3, 2, 12, 180000.00),
    (3, 6, 5, 750000.00),
    (4, 4, 12, 420000.00),
    (4, 14, 4, 1100000.00),
    (5, 5, 8, 310000.00),
    (5, 7, 6, 820000.00),
    (5, 13, 10, 95000.00),
    (6, 10, 6, 165000.00),
    (6, 12, 4, 610000.00);
GO

-- INSERT TABLA VENTAS 
INSERT INTO dbo.VENTAS (NumeroFactura, Fecha, IdCliente, IdUsuario, TotalFinal) VALUES 
    ('00000001', DATEADD(DAY, -12, GETDATE()), 1, 2, 675000.00),
    ('00000002', DATEADD(DAY, -9, GETDATE()), 2, 3, 379500.00),
    ('00000003', DATEADD(DAY, -6, GETDATE()), 5, 2, 1092000.00),
    ('00000004', DATEADD(DAY, -4, GETDATE()), 3, 3, 1025000.00),
    ('00000005', DATEADD(DAY, -1, GETDATE()), 6, 2, 624000.00);
GO

-- INSERT TABLA DETALLE_VENTAS
INSERT INTO dbo.DETALLE_VENTAS (IdVenta, IdProducto, Cantidad, PrecioUnitario) VALUES 
    (1, 1, 1, 675000.00),
    (2, 2, 1, 252000.00),
    (2, 3, 1, 127500.00),
    (3, 4, 2, 546000.00),
    (4, 7, 1, 1025000.00),
    (5, 9, 1, 624000.00);
GO

use COMERCIO_DB
GO

drop database COMERCIO_DB
GO

use master;
go

alter database COMERCIO_DB set single_user with rollback immediate;
go

drop database COMERCIO_DB;
GO
