
   ============================================================ */
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-01', 'STAGING', 'Validez', 'stg_detalle_pedido',
       'cantidad > 0', 'ERROR',
       COUNT(*), COALESCE(SUM(cantidad <= 0), 0)
FROM jardineria_staging.stg_detalle_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-02', 'STAGING', 'Validez', 'stg_detalle_pedido',
       'precio_unidad > 0', 'ERROR',
       COUNT(*), COALESCE(SUM(precio_unidad <= 0), 0)
FROM jardineria_staging.stg_detalle_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-03', 'STAGING', 'Validez', 'stg_detalle_pedido',
       'numero_linea > 0', 'ERROR',
       COUNT(*), COALESCE(SUM(numero_linea <= 0), 0)
FROM jardineria_staging.stg_detalle_pedido;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-04', 'STAGING', 'Validez', 'stg_producto',
       'precio_venta > 0', 'ERROR',
       COUNT(*), COALESCE(SUM(precio_venta <= 0), 0)
FROM jardineria_staging.stg_producto;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-05', 'STAGING', 'Validez', 'stg_producto',
       'cantidad_en_stock >= 0', 'ERROR',
       COUNT(*), COALESCE(SUM(cantidad_en_stock < 0), 0)
FROM jardineria_staging.stg_producto;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-06', 'STAGING', 'Validez', 'stg_producto',
       'precio_venta >= precio_proveedor (producto no se vende bajo costo)', 'WARN',
       COUNT(*), COALESCE(SUM(precio_venta < precio_proveedor), 0)
FROM jardineria_staging.stg_producto;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-07', 'STAGING', 'Validez', 'stg_pago',
       'total > 0', 'ERROR',
       COUNT(*), COALESCE(SUM(total <= 0), 0)
FROM jardineria_staging.stg_pago;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-08', 'STAGING', 'Validez', 'stg_pago',
       'forma_pago dentro del dominio (PayPal, Transferencia, Cheque)', 'ERROR',
       COUNT(*), COALESCE(SUM(forma_pago NOT IN ('PayPal','Transferencia','Cheque')), 0)
FROM jardineria_staging.stg_pago;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-09', 'STAGING', 'Validez', 'stg_cliente',
       'limite_credito >= 0', 'ERROR',
       COUNT(*), COALESCE(SUM(limite_credito < 0), 0)
FROM jardineria_staging.stg_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'VAL-10', 'STAGING', 'Validez', 'stg_pedido',
       'estado dentro del dominio (Entregado, Pendiente, Rechazado)', 'ERROR',
       COUNT(*), COALESCE(SUM(estado NOT IN ('Entregado','Pendiente','Rechazado')), 0)
FROM jardineria_staging.stg_pedido;


