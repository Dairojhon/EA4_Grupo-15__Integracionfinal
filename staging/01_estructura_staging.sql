DROP DATABASE IF EXISTS jardineria_staging;
CREATE DATABASE jardineria_staging CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jardineria_staging;


CREATE TABLE etl_control_carga (
  id_lote      INT NOT NULL AUTO_INCREMENT,
  fecha_inicio DATETIME NOT NULL,
  fecha_fin    DATETIME NULL,
  estado       VARCHAR(15) NOT NULL,   
  PRIMARY KEY (id_lote)
) ;

CREATE TABLE etl_log (
  id_log          INT AUTO_INCREMENT PRIMARY KEY,
  fecha_hora      DATETIME DEFAULT CURRENT_TIMESTAMP,
  etapa           VARCHAR(20)  NOT NULL,
  objeto          VARCHAR(60)  NOT NULL,
  verificacion    VARCHAR(150) NOT NULL,
  valor_esperado  BIGINT NULL,
  valor_obtenido  BIGINT NULL,
  resultado       VARCHAR(10)  NOT NULL      -- OK / ERROR / INFO
);


CREATE TABLE stg_oficina (
  ID_oficina   INT,
  Descripcion  VARCHAR(10),
  ciudad       VARCHAR(30),
  pais         VARCHAR(50),
  region       VARCHAR(50),
  id_lote      INT,
  fecha_carga  DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen       VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_empleado (
  ID_empleado  INT,
  nombre       VARCHAR(50),
  apellido1    VARCHAR(50),
  apellido2    VARCHAR(50),
  ID_oficina   INT,
  ID_jefe      INT,
  puesto       VARCHAR(50),
  id_lote      INT,
  fecha_carga  DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen       VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_categoria_producto (
  Id_Categoria    INT,
  Desc_Categoria  VARCHAR(50),
  id_lote         INT,
  fecha_carga     DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen          VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_cliente (
  ID_cliente              INT,
  nombre_cliente          VARCHAR(50),
  ciudad                  VARCHAR(50),
  region                  VARCHAR(50),
  pais                    VARCHAR(50),
  ID_empleado_rep_ventas  INT,
  limite_credito          NUMERIC(15,2),
  id_lote                 INT,
  fecha_carga             DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen                  VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_pedido (
  ID_pedido       INT,
  fecha_pedido    DATE,
  fecha_esperada  DATE,
  fecha_entrega   DATE,
  estado          VARCHAR(15),
  ID_cliente      INT,
  id_lote         INT,
  fecha_carga     DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen          VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_producto (
  ID_producto        VARCHAR(15),
  nombre             VARCHAR(70),
  Categoria          INT,
  proveedor          VARCHAR(50),
  cantidad_en_stock  SMALLINT,
  precio_venta       NUMERIC(15,2),
  precio_proveedor   NUMERIC(15,2),
  id_lote            INT,
  fecha_carga        DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen             VARCHAR(30) DEFAULT 'jardineria'
) ;

CREATE TABLE stg_detalle_pedido (
  ID_pedido      INT,
  ID_producto    VARCHAR(15),
  cantidad       INT,
  precio_unidad  NUMERIC(15,2),
  numero_linea   SMALLINT,
  id_lote        INT,
  fecha_carga    DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen         VARCHAR(30) DEFAULT 'jardineria'
);

CREATE TABLE stg_pago (
  ID_cliente      INT,
  forma_pago      VARCHAR(40),
  id_transaccion  VARCHAR(50),
  fecha_pago      DATE,
  total           NUMERIC(15,2),
  id_lote         INT,
  fecha_carga     DATETIME DEFAULT CURRENT_TIMESTAMP,
  origen          VARCHAR(30) DEFAULT 'jardineria'
);