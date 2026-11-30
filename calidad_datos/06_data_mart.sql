
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);

te_origen única
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-01', 'DATA MART', 'Unicidad', 'dim_cliente',
       'Clave natural id_cliente_origen única', 'ERROR',
       COUNT(*), COUNT(*)-COUNT(DISTINCT id_cliente_origen)
FROM jardineria_dm.dim_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-02', 'DATA MART', 'Unicidad', 'dim_producto',
       'Clave natural codigo_producto única', 'ERROR',
       COUNT(*), COUNT(*)-COUNT(DISTINCT codigo_producto)
FROM jardineria_dm.dim_producto;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-03', 'DATA MART', 'Unicidad', 'dim_empleado',
       'Clave natural id_empleado_origen única', 'ERROR',
       COUNT(*), COUNT(*)-COUNT(DISTINCT id_empleado_origen)
FROM jardineria_dm.dim_empleado;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-04', 'DATA MART', 'Unicidad', 'dim_estado_pedido',
       'Estado único', 'ERROR',
       COUNT(*), COUNT(*)-COUNT(DISTINCT estado)
FROM jardineria_dm.dim_estado_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-05', 'DATA MART', 'Unicidad', 'dim_cliente',
       'Sin duplicados lógicos (nombre + ciudad + país): el ETL dejó solo el cliente canónico', 'ERROR',
       COUNT(*), COUNT(*)-COUNT(DISTINCT CONCAT_WS('|',nombre_cliente,ciudad,pais))
FROM jardineria_dm.dim_cliente;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-06', 'DATA MART', 'Validez', 'dim_cliente',
       'País normalizado', 'ERROR',
       COUNT(*), COALESCE(SUM(pais NOT IN ('España','EEUU','Francia','Reino Unido','Australia','Japón')),0)
FROM jardineria_dm.dim_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-07', 'DATA MART', 'Validez', 'dim_cliente',
       'rango_credito coherente con limite_credito (Bajo <10000, Medio <50000, Alto)', 'ERROR',
       COUNT(*), COALESCE(SUM(rango_credito <> CASE WHEN limite_credito IS NULL THEN 'Sin definir' WHEN limite_credito<10000 THEN 'Bajo' WHEN limite_credito<50000 THEN 'Medio' ELSE 'Alto' END),0)
FROM jardineria_dm.dim_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'DM-08', 'DATA MART', 'Validez', 'dim_estado_pedido',
       'es_venta_efectiva = 0 solo para ''Rechazado''', 'ERROR',
       COUNT(*), COALESCE(SUM(es_venta_efectiva <> IF(estado='Rechazado',0,1)),0)
FROM jardineria_dm.dim_estado_pedido;

