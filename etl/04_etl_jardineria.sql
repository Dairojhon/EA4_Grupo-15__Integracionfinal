SET NAMES utf8mb4;
SET SQL_SAFE_UPDATES = 0;
SET FOREIGN_KEY_CHECKS = 1;

/* ============================================================
   0. PREPARACIÓN
   Todas las limpiezas se ejecutan sobre jardineria_staging.
   ============================================================ */
USE jardineria_staging;

DROP DATABASE IF EXISTS jardineria_dm;
CREATE DATABASE jardineria_dm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Tablas auxiliares del ETL (se recrean en cada ejecución)
DROP TABLE IF EXISTS map_pais;
DROP TABLE IF EXISTS map_cliente_canonico;
DROP TABLE IF EXISTS map_pedido_calidad;


/* ============================================================
   1. LIMPIEZA: eliminar espacios sobrantes y convertir vacíos en NULL
   ============================================================ */
UPDATE stg_oficina
SET Descripcion = TRIM(Descripcion),
    ciudad      = TRIM(ciudad),
    pais        = TRIM(pais),
    region      = NULLIF(TRIM(region), '');

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_oficina', 'Limpieza TRIM/NULLIF: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_empleado
SET nombre    = TRIM(nombre),
    apellido1 = TRIM(apellido1),
    apellido2 = NULLIF(TRIM(apellido2), ''),
    puesto    = TRIM(puesto);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_empleado', 'Limpieza TRIM/NULLIF: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_categoria_producto
SET Desc_Categoria = TRIM(Desc_Categoria);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_categoria_producto', 'Limpieza TRIM: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_cliente
SET nombre_cliente = TRIM(nombre_cliente),
    ciudad         = TRIM(ciudad),
    region         = NULLIF(TRIM(region), ''),
    pais           = NULLIF(TRIM(pais), '');

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_cliente', 'Limpieza TRIM/NULLIF: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_producto
SET ID_producto = TRIM(ID_producto),
    nombre      = TRIM(nombre),
    proveedor   = NULLIF(TRIM(proveedor), '');

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_producto', 'Limpieza TRIM/NULLIF: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_detalle_pedido
SET ID_producto = TRIM(ID_producto);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_detalle_pedido', 'Limpieza TRIM: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_pedido
SET estado = TRIM(estado);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('TRANSFORMACION', 'stg_pedido', 'Limpieza TRIM: filas modificadas', ROW_COUNT(), 'INFO');


/* ============================================================
   2. NORMALIZAR PAÍSES
   ============================================================ */
CREATE TABLE map_pais (
  pais_origen      VARCHAR(50) NOT NULL PRIMARY KEY,
  pais_normalizado VARCHAR(50) NOT NULL
);

INSERT INTO map_pais (pais_origen, pais_normalizado)
VALUES ('Spain',          'España'),
       ('España',         'España'),
       ('USA',            'EEUU'),
       ('EEUU',           'EEUU'),
       ('France',         'Francia'),
       ('Francia',        'Francia'),
       ('United Kingdom', 'Reino Unido'),
       ('Inglaterra',     'Reino Unido'),
       ('Australia',      'Australia'),
       ('Japón',          'Japón');

UPDATE stg_cliente c
JOIN map_pais m ON m.pais_origen = c.pais
SET c.pais = m.pais_normalizado;

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('NORMALIZAR', 'stg_cliente', 'Normalización de país: filas modificadas', ROW_COUNT(), 'INFO');

UPDATE stg_oficina o
JOIN map_pais m ON m.pais_origen = o.pais
SET o.pais = m.pais_normalizado;

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
VALUES ('NORMALIZAR', 'stg_oficina', 'Normalización de país: filas modificadas', ROW_COUNT(), 'INFO');


/* ============================================================
   3. CLIENTES DUPLICADOS
   El staging no tiene teléfono ni dirección, por lo que se
   considera duplicado a un cliente con el mismo nombre, ciudad y país.
   Se conserva el ID menor como canónico (tabla auxiliar, sin
   modificar la estructura del staging).
   ============================================================ */
CREATE TABLE map_cliente_canonico AS
SELECT c.ID_cliente AS id_cliente,
       x.id_canonico
FROM stg_cliente c
JOIN (
      SELECT nombre_cliente, ciudad, pais, MIN(ID_cliente) AS id_canonico
      FROM stg_cliente
      GROUP BY nombre_cliente, ciudad, pais
     ) x
  ON  x.nombre_cliente = c.nombre_cliente
  AND x.ciudad <=> c.ciudad
  AND x.pais   <=> c.pais;

ALTER TABLE map_cliente_canonico ADD PRIMARY KEY (id_cliente);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
SELECT 'DUPLICADOS', 'stg_cliente',
       'Clientes duplicados descartados (ID <> ID canónico)',
       COUNT(*), 'INFO'
FROM map_cliente_canonico
WHERE id_cliente <> id_canonico;


/* ============================================================
   4. CALIDAD DE FECHAS DE PEDIDO
   El staging no tiene columna calidad_fecha: se calcula en una tabla auxiliar.
   ============================================================ */
CREATE TABLE map_pedido_calidad AS
SELECT ID_pedido AS id_pedido,
       CASE
         WHEN fecha_entrega IS NOT NULL AND fecha_entrega < fecha_pedido
              THEN 'ENTREGA_ANTERIOR_A_PEDIDO'
         WHEN estado = 'Entregado' AND fecha_entrega IS NULL
              THEN 'ENTREGADO_SIN_FECHA'
         ELSE 'OK'
       END AS calidad_fecha
FROM stg_pedido;

ALTER TABLE map_pedido_calidad ADD PRIMARY KEY (id_pedido);

INSERT INTO etl_log (etapa, objeto, verificacion, valor_obtenido, resultado)
SELECT 'MARCACION_CALIDAD', 'stg_pedido',
       CONCAT('Pedidos marcados con calidad_fecha = ', calidad_fecha),
       COUNT(*), 'INFO'
FROM map_pedido_calidad
WHERE calidad_fecha <> 'OK'
GROUP BY calidad_fecha;


/* ============================================================
   5. DATA MART
   ============================================================ */
USE jardineria_dm;

/* 5.1 Dimensiones */
CREATE TABLE dim_tiempo (
  sk_tiempo        INT NOT NULL PRIMARY KEY,
  fecha            DATE NULL,
  anio             SMALLINT,
  semestre         TINYINT,
  trimestre        TINYINT,
  mes              TINYINT,
  nombre_mes       VARCHAR(12),
  dia              TINYINT,
  dia_semana       TINYINT,
  nombre_dia       VARCHAR(12),
  es_fin_de_semana TINYINT
);

CREATE TABLE dim_cliente (
  sk_cliente        INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente_origen INT NOT NULL,
  nombre_cliente    VARCHAR(50) NOT NULL,
  ciudad            VARCHAR(50),
  region            VARCHAR(50),
  pais              VARCHAR(50),
  limite_credito    DECIMAL(15,2),
  rango_credito     VARCHAR(12),
  UNIQUE KEY uk_cliente_origen (id_cliente_origen)
);

CREATE TABLE dim_producto (
  sk_producto        INT AUTO_INCREMENT PRIMARY KEY,
  codigo_producto    VARCHAR(15) NOT NULL,   -- ID_producto del staging (clave natural)
  nombre             VARCHAR(70) NOT NULL,
  categoria          VARCHAR(50),
  proveedor          VARCHAR(50),
  precio_venta_lista DECIMAL(15,2),
  precio_proveedor   DECIMAL(15,2),
  UNIQUE KEY uk_producto_origen (codigo_producto)
);

CREATE TABLE dim_empleado (
  sk_empleado        INT AUTO_INCREMENT PRIMARY KEY,
  id_empleado_origen INT NOT NULL,
  nombre_completo    VARCHAR(160) NOT NULL,
  puesto             VARCHAR(50),
  oficina            VARCHAR(10),
  ciudad_oficina     VARCHAR(30),
  pais_oficina       VARCHAR(50),
  jefe               VARCHAR(160),
  UNIQUE KEY uk_empleado_origen (id_empleado_origen)
);

CREATE TABLE dim_estado_pedido (
  sk_estado         INT AUTO_INCREMENT PRIMARY KEY,
  estado            VARCHAR(15) NOT NULL,
  es_venta_efectiva TINYINT NOT NULL,   -- 0 si el pedido fue rechazado
  UNIQUE KEY uk_estado (estado)
);

/* 5.2 Tabla de hechos: una fila por línea de pedido
   (stg_detalle_pedido no tiene ID propio: se usa una clave sustituta) */
CREATE TABLE fact_ventas (
  sk_venta          INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido         INT NOT NULL,          -- dimensión degenerada
  numero_linea      SMALLINT NOT NULL,     -- dimensión degenerada
  sk_tiempo_pedido  INT NOT NULL,
  sk_tiempo_entrega INT NOT NULL,
  sk_cliente        INT NOT NULL,
  sk_producto       INT NOT NULL,
  sk_empleado       INT NOT NULL,
  sk_estado         INT NOT NULL,
  cantidad          INT NOT NULL,
  precio_unidad     DECIMAL(15,2) NOT NULL,
  importe_venta     DECIMAL(17,2) NOT NULL,
  costo_total       DECIMAL(17,2) NOT NULL,
  margen            DECIMAL(17,2) NOT NULL,
  dias_entrega      INT NULL,
  calidad_fecha     VARCHAR(30) NOT NULL,
  KEY ix_pedido_linea (id_pedido, numero_linea),
  FOREIGN KEY (sk_tiempo_pedido)  REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_tiempo_entrega) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_cliente)        REFERENCES dim_cliente(sk_cliente),
  FOREIGN KEY (sk_producto)       REFERENCES dim_producto(sk_producto),
  FOREIGN KEY (sk_empleado)       REFERENCES dim_empleado(sk_empleado),
  FOREIGN KEY (sk_estado)         REFERENCES dim_estado_pedido(sk_estado)
);

/* 5.3 Cargar dimensiones */

-- dim_tiempo: calendario completo desde el primer año hasta el último año con fechas
CREATE TABLE jardineria_staging.tmp_digitos (n TINYINT PRIMARY KEY);

INSERT INTO jardineria_staging.tmp_digitos (n)
VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);

INSERT INTO dim_tiempo (sk_tiempo, fecha, anio, semestre, trimestre, mes, nombre_mes,
                        dia, dia_semana, nombre_dia, es_fin_de_semana)
SELECT CAST(DATE_FORMAT(t.f, '%Y%m%d') AS UNSIGNED),
       t.f,
       YEAR(t.f),
       IF(MONTH(t.f) <= 6, 1, 2),
       QUARTER(t.f),
       MONTH(t.f),
       ELT(MONTH(t.f), 'Enero','Febrero','Marzo','Abril','Mayo','Junio',
                       'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
       DAY(t.f),
       WEEKDAY(t.f) + 1,
       ELT(WEEKDAY(t.f) + 1, 'Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo'),
       IF(WEEKDAY(t.f) >= 5, 1, 0)
FROM (
      SELECT DATE_ADD(MAKEDATE(y.ini, 1),
                      INTERVAL (a.n + 10 * b.n + 100 * c.n + 1000 * e.n) DAY) AS f,
             y.fin
      FROM jardineria_staging.tmp_digitos a
      CROSS JOIN jardineria_staging.tmp_digitos b
      CROSS JOIN jardineria_staging.tmp_digitos c
      CROSS JOIN jardineria_staging.tmp_digitos e
      CROSS JOIN (
            SELECT YEAR(MIN(fecha_pedido)) AS ini,
                   YEAR(GREATEST(MAX(fecha_pedido),
                                 MAX(fecha_esperada),
                                 IFNULL(MAX(fecha_entrega), '1900-01-01'))) AS fin
            FROM jardineria_staging.stg_pedido
      ) y
     ) t
WHERE YEAR(t.f) <= t.fin;

-- Miembro "Sin definir" para pedidos sin fecha de entrega
INSERT INTO dim_tiempo (sk_tiempo, fecha, anio, semestre, trimestre, mes, nombre_mes,
                        dia, dia_semana, nombre_dia, es_fin_de_semana)
VALUES (0, NULL, NULL, NULL, NULL, NULL, 'Sin definir', NULL, NULL, 'Sin definir', NULL);

DROP TABLE jardineria_staging.tmp_digitos;

-- dim_cliente: solo clientes canónicos
INSERT INTO dim_cliente (id_cliente_origen, nombre_cliente, ciudad, region, pais,
                         limite_credito, rango_credito)
SELECT c.ID_cliente,
       c.nombre_cliente,
       c.ciudad,
       c.region,
       c.pais,
       c.limite_credito,
       CASE
         WHEN c.limite_credito IS NULL  THEN 'Sin definir'
         WHEN c.limite_credito < 10000  THEN 'Bajo'
         WHEN c.limite_credito < 50000  THEN 'Medio'
         ELSE 'Alto'
       END
FROM jardineria_staging.stg_cliente c
JOIN jardineria_staging.map_cliente_canonico m
  ON m.id_cliente = c.ID_cliente
WHERE m.id_cliente = m.id_canonico;

-- dim_producto
INSERT INTO dim_producto (codigo_producto, nombre, categoria, proveedor,
                          precio_venta_lista, precio_proveedor)
SELECT p.ID_producto,
       p.nombre,
       cat.Desc_Categoria,
       p.proveedor,
       p.precio_venta,
       p.precio_proveedor
FROM jardineria_staging.stg_producto p
LEFT JOIN jardineria_staging.stg_categoria_producto cat
  ON cat.Id_Categoria = p.Categoria;

-- dim_empleado
INSERT INTO dim_empleado (id_empleado_origen, nombre_completo, puesto, oficina,
                          ciudad_oficina, pais_oficina, jefe)
SELECT e.ID_empleado,
       CONCAT_WS(' ', e.nombre, e.apellido1, e.apellido2),
       e.puesto,
       o.Descripcion,
       o.ciudad,
       o.pais,
       CONCAT_WS(' ', j.nombre, j.apellido1, j.apellido2)
FROM jardineria_staging.stg_empleado e
LEFT JOIN jardineria_staging.stg_oficina o
  ON o.ID_oficina = e.ID_oficina
LEFT JOIN jardineria_staging.stg_empleado j
  ON j.ID_empleado = e.ID_jefe;

-- dim_estado_pedido
INSERT INTO dim_estado_pedido (estado, es_venta_efectiva)
SELECT DISTINCT estado,
       IF(estado = 'Rechazado', 0, 1)
FROM jardineria_staging.stg_pedido;

/* 5.4 Tabla de hechos */
INSERT INTO fact_ventas (
  id_pedido, numero_linea, sk_tiempo_pedido, sk_tiempo_entrega,
  sk_cliente, sk_producto, sk_empleado, sk_estado,
  cantidad, precio_unidad, importe_venta, costo_total, margen,
  dias_entrega, calidad_fecha
)
SELECT d.ID_pedido,
       d.numero_linea,
       CAST(DATE_FORMAT(p.fecha_pedido, '%Y%m%d') AS UNSIGNED),
       IFNULL(CAST(DATE_FORMAT(p.fecha_entrega, '%Y%m%d') AS UNSIGNED), 0),
       dc.sk_cliente,
       dp.sk_producto,
       de.sk_empleado,
       ds.sk_estado,
       d.cantidad,
       d.precio_unidad,
       d.cantidad * d.precio_unidad,
       d.cantidad * pr.precio_proveedor,
       d.cantidad * (d.precio_unidad - pr.precio_proveedor),
       CASE
         WHEN q.calidad_fecha = 'OK' AND p.fecha_entrega IS NOT NULL
              THEN DATEDIFF(p.fecha_entrega, p.fecha_pedido)
       END,
       q.calidad_fecha
FROM jardineria_staging.stg_detalle_pedido d
JOIN jardineria_staging.stg_pedido p
  ON p.ID_pedido = d.ID_pedido
JOIN jardineria_staging.map_pedido_calidad q
  ON q.id_pedido = p.ID_pedido
JOIN jardineria_staging.stg_cliente c
  ON c.ID_cliente = p.ID_cliente
JOIN jardineria_staging.map_cliente_canonico m
  ON m.id_cliente = c.ID_cliente
JOIN jardineria_staging.stg_producto pr
  ON pr.ID_producto = d.ID_producto
JOIN dim_cliente dc
  ON dc.id_cliente_origen = m.id_canonico      
JOIN dim_producto dp
  ON dp.codigo_producto = d.ID_producto
JOIN dim_empleado de
  ON de.id_empleado_origen = c.ID_empleado_rep_ventas
JOIN dim_estado_pedido ds
  ON ds.estado = p.estado;


/* ============================================================
   6. VERIFICACIÓN DE LA CARGA (todo contra staging)
   ============================================================ */
INSERT INTO jardineria_staging.etl_log
       (etapa, objeto, verificacion, valor_esperado, valor_obtenido, resultado)
SELECT 'CARGA', t.objeto, t.verificacion, t.esperado, t.obtenido,
       IF(t.esperado = t.obtenido, 'OK', 'ERROR')
FROM (
  SELECT 'dim_cliente' objeto,
         'Filas = clientes únicos en staging' verificacion,
         (SELECT COUNT(*) FROM jardineria_staging.map_cliente_canonico
           WHERE id_cliente = id_canonico) esperado,
         (SELECT COUNT(*) FROM dim_cliente) obtenido

  UNION ALL
  SELECT 'dim_producto', 'Filas = productos en staging',
         (SELECT COUNT(*) FROM jardineria_staging.stg_producto),
         (SELECT COUNT(*) FROM dim_producto)

  UNION ALL
  SELECT 'dim_empleado', 'Filas = empleados en staging',
         (SELECT COUNT(*) FROM jardineria_staging.stg_empleado),
         (SELECT COUNT(*) FROM dim_empleado)

  UNION ALL
  SELECT 'dim_estado_pedido', 'Filas = estados distintos en staging',
         (SELECT COUNT(DISTINCT estado) FROM jardineria_staging.stg_pedido),
         (SELECT COUNT(*) FROM dim_estado_pedido)

  UNION ALL
  SELECT 'dim_tiempo',
         'Todas las fechas de pedido/entrega existen en la dimensión (fechas sin dimensión = 0)',
         0,
         (SELECT COUNT(*)
            FROM jardineria_staging.stg_pedido p
           WHERE NOT EXISTS (SELECT 1 FROM dim_tiempo t WHERE t.fecha = p.fecha_pedido)
              OR (p.fecha_entrega IS NOT NULL
                  AND NOT EXISTS (SELECT 1 FROM dim_tiempo t WHERE t.fecha = p.fecha_entrega)))

  UNION ALL
  SELECT 'fact_ventas', 'Filas = líneas de detalle de staging',
         (SELECT COUNT(*) FROM jardineria_staging.stg_detalle_pedido),
         (SELECT COUNT(*) FROM fact_ventas)

  UNION ALL
  SELECT 'fact_ventas', 'Suma de cantidad = staging',
         (SELECT SUM(cantidad) FROM jardineria_staging.stg_detalle_pedido),
         (SELECT SUM(cantidad) FROM fact_ventas)

  UNION ALL
  SELECT 'fact_ventas', 'Suma de importe_venta = staging (redondeado)',
         (SELECT ROUND(SUM(cantidad * precio_unidad)) FROM jardineria_staging.stg_detalle_pedido),
         (SELECT ROUND(SUM(importe_venta)) FROM fact_ventas)

  UNION ALL
  SELECT 'fact_ventas', 'Pedidos distintos con detalle = staging',
         (SELECT COUNT(DISTINCT ID_pedido) FROM jardineria_staging.stg_detalle_pedido),
         (SELECT COUNT(DISTINCT id_pedido) FROM fact_ventas)

  UNION ALL
  SELECT 'fact_ventas', 'Cliente duplicado reasignado: líneas sin cliente válido',
         0,
         (SELECT COUNT(*)
            FROM fact_ventas f
            LEFT JOIN dim_cliente c ON c.sk_cliente = f.sk_cliente
           WHERE c.sk_cliente IS NULL)

  UNION ALL
  SELECT 'fact_ventas', 'Identidad contable: importe_venta - costo_total = margen (filas incoherentes)',
         0,
         (SELECT COUNT(*) FROM fact_ventas WHERE importe_venta - costo_total <> margen)
) t;


/* ============================================================
   7. CONSULTAS EN EL MODELO ESTRELLA
   ============================================================ */
-- Ventas efectivas por año y categoría de producto
SELECT t.anio,
       p.categoria,
       SUM(f.cantidad)      AS unidades,
       SUM(f.importe_venta) AS ventas,
       SUM(f.margen)        AS margen
FROM fact_ventas f
JOIN dim_tiempo t         ON t.sk_tiempo = f.sk_tiempo_pedido
JOIN dim_producto p       ON p.sk_producto = f.sk_producto
JOIN dim_estado_pedido e  ON e.sk_estado = f.sk_estado
WHERE e.es_venta_efectiva = 1
GROUP BY t.anio, p.categoria
ORDER BY t.anio, ventas DESC;

-- Ventas por país de la oficina del representante y estado del pedido
SELECT em.pais_oficina,
       e.estado,
       COUNT(DISTINCT f.id_pedido) AS pedidos,
       SUM(f.importe_venta)        AS ventas
FROM fact_ventas f
JOIN dim_empleado em      ON em.sk_empleado = f.sk_empleado
JOIN dim_estado_pedido e  ON e.sk_estado = f.sk_estado
GROUP BY em.pais_oficina, e.estado
ORDER BY em.pais_oficina, e.estado;

-- Los 5 clientes con mayor volumen de ventas efectivas
SELECT c.nombre_cliente,
       c.pais,
       c.rango_credito,
       SUM(f.importe_venta) AS ventas
FROM fact_ventas f
JOIN dim_cliente c        ON c.sk_cliente = f.sk_cliente
JOIN dim_estado_pedido e  ON e.sk_estado = f.sk_estado
WHERE e.es_venta_efectiva = 1
GROUP BY c.nombre_cliente, c.pais, c.rango_credito
ORDER BY ventas DESC
LIMIT 5;

-- Resultado de los controles ETL
SELECT etapa, objeto, verificacion, valor_esperado, valor_obtenido, resultado
FROM jardineria_staging.etl_log
ORDER BY id_log;
