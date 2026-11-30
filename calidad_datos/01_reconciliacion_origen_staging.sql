/* ============================================================
   01. RECONCILIACIÓN ORIGEN -> STAGING
   Verifica que la extracción no perdió ni alteró datos (conteos y sumas de control).
   Cada prueba inserta una fila en jardineria_dq.dq_resultados:
   filas_evaluadas y filas_error. El campo 'resultado' se calcula solo:
     PASS = 0 filas con error
     FAIL = hay errores y la severidad es ERROR (bloqueante)
     WARN = hay errores y la severidad es WARN (anomalía conocida)
   ============================================================ */
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);

-- REC-01 | Conteo de filas origen = staging (oficina)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-01', 'STAGING', 'Reconciliación', 'stg_oficina',
       'Conteo de filas origen = staging (oficina)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.oficina), ABS((SELECT COUNT(*) FROM jardineria.oficina) - (SELECT COUNT(*) FROM jardineria_staging.stg_oficina))
FROM DUAL;

-- REC-02 | Conteo de filas origen = staging (empleado)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-02', 'STAGING', 'Reconciliación', 'stg_empleado',
       'Conteo de filas origen = staging (empleado)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.empleado), ABS((SELECT COUNT(*) FROM jardineria.empleado) - (SELECT COUNT(*) FROM jardineria_staging.stg_empleado))
FROM DUAL;

-- REC-03 | Conteo de filas origen = staging (categoria_producto)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-03', 'STAGING', 'Reconciliación', 'stg_categoria_producto',
       'Conteo de filas origen = staging (categoria_producto)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.categoria_producto), ABS((SELECT COUNT(*) FROM jardineria.categoria_producto) - (SELECT COUNT(*) FROM jardineria_staging.stg_categoria_producto))
FROM DUAL;

-- REC-04 | Conteo de filas origen = staging (cliente)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-04', 'STAGING', 'Reconciliación', 'stg_cliente',
       'Conteo de filas origen = staging (cliente)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.cliente), ABS((SELECT COUNT(*) FROM jardineria.cliente) - (SELECT COUNT(*) FROM jardineria_staging.stg_cliente))
FROM DUAL;

-- REC-05 | Conteo de filas origen = staging (pedido)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-05', 'STAGING', 'Reconciliación', 'stg_pedido',
       'Conteo de filas origen = staging (pedido)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.pedido), ABS((SELECT COUNT(*) FROM jardineria.pedido) - (SELECT COUNT(*) FROM jardineria_staging.stg_pedido))
FROM DUAL;

-- REC-06 | Conteo de filas origen = staging (producto)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-06', 'STAGING', 'Reconciliación', 'stg_producto',
       'Conteo de filas origen = staging (producto)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.producto), ABS((SELECT COUNT(*) FROM jardineria.producto) - (SELECT COUNT(*) FROM jardineria_staging.stg_producto))
FROM DUAL;

-- REC-07 | Conteo de filas origen = staging (detalle_pedido)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-07', 'STAGING', 'Reconciliación', 'stg_detalle_pedido',
       'Conteo de filas origen = staging (detalle_pedido)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.detalle_pedido), ABS((SELECT COUNT(*) FROM jardineria.detalle_pedido) - (SELECT COUNT(*) FROM jardineria_staging.stg_detalle_pedido))
FROM DUAL;

-- REC-08 | Conteo de filas origen = staging (pago)
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-08', 'STAGING', 'Reconciliación', 'stg_pago',
       'Conteo de filas origen = staging (pago)', 'ERROR',
       (SELECT COUNT(*) FROM jardineria.pago), ABS((SELECT COUNT(*) FROM jardineria.pago) - (SELECT COUNT(*) FROM jardineria_staging.stg_pago))
FROM DUAL;

-- REC-09 | Suma de pagos (total) origen = staging
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-09', 'STAGING', 'Reconciliación', 'stg_pago',
       'Suma de pagos (total) origen = staging', 'ERROR',
       1, IF(ABS(IFNULL((SELECT SUM(total) FROM jardineria.pago),0) - IFNULL((SELECT SUM(total) FROM jardineria_staging.stg_pago),0)) > 0.005, 1, 0)
FROM DUAL;

-- REC-10 | Suma de ventas (cantidad x precio_unidad) origen = staging
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-10', 'STAGING', 'Reconciliación', 'stg_detalle_pedido',
       'Suma de ventas (cantidad x precio_unidad) origen = staging', 'ERROR',
       1, IF(ABS(IFNULL((SELECT SUM(cantidad*precio_unidad) FROM jardineria.detalle_pedido),0) - IFNULL((SELECT SUM(cantidad*precio_unidad) FROM jardineria_staging.stg_detalle_pedido),0)) > 0.005, 1, 0)
FROM DUAL;

-- REC-11 | Valor de inventario (stock x precio_venta) origen = staging
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-11', 'STAGING', 'Reconciliación', 'stg_producto',
       'Valor de inventario (stock x precio_venta) origen = staging', 'ERROR',
       1, IF(ABS(IFNULL((SELECT SUM(cantidad_en_stock*precio_venta) FROM jardineria.producto),0) - IFNULL((SELECT SUM(cantidad_en_stock*precio_venta) FROM jardineria_staging.stg_producto),0)) > 0.005, 1, 0)
FROM DUAL;

-- REC-12 | Suma de limite_credito origen = staging
INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REC-12', 'STAGING', 'Reconciliación', 'stg_cliente',
       'Suma de limite_credito origen = staging', 'ERROR',
       1, IF(ABS(IFNULL((SELECT SUM(limite_credito) FROM jardineria.cliente),0) - IFNULL((SELECT SUM(limite_credito) FROM jardineria_staging.stg_cliente),0)) > 0.005, 1, 0)
FROM DUAL;
