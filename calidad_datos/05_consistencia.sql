
   
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-01', 'STAGING', 'Consistencia', 'stg_pedido',
       'fecha_esperada >= fecha_pedido', 'WARN',
       COUNT(*), COALESCE(SUM(fecha_esperada < fecha_pedido), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-02', 'STAGING', 'Consistencia', 'stg_pedido',
       'fecha_entrega >= fecha_pedido (cuando existe)', 'WARN',
       COUNT(*), COALESCE(SUM(fecha_entrega IS NOT NULL AND fecha_entrega < fecha_pedido), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-03', 'STAGING', 'Consistencia', 'stg_pedido',
       'Pedido ''Entregado'' debe tener fecha_entrega', 'WARN',
       COUNT(*), COALESCE(SUM(estado='Entregado' AND fecha_entrega IS NULL), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-04', 'STAGING', 'Consistencia', 'stg_pedido',
       'Pedido NO entregado no debería tener fecha_entrega', 'WARN',
       COUNT(*), COALESCE(SUM(estado<>'Entregado' AND fecha_entrega IS NOT NULL), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-05', 'STAGING', 'Consistencia', 'stg_pedido',
       'Entrega dentro del plazo (fecha_entrega <= fecha_esperada)', 'WARN',
       COUNT(*), COALESCE(SUM(fecha_entrega IS NOT NULL AND fecha_entrega > fecha_esperada), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'CON-06', 'STAGING', 'Consistencia', 'stg_empleado',
       'Ningún empleado es su propio jefe', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_jefe = ID_empleado), 0)
FROM jardineria_staging.stg_empleado;

