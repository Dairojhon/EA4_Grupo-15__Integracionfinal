
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-01', 'STAGING', 'Integridad referencial', 'stg_pedido',
       'Todo pedido apunta a un cliente existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_cliente IS NULL), 0)
FROM jardineria_staging.stg_pedido c LEFT JOIN jardineria_staging.stg_cliente p ON p.ID_cliente = c.ID_cliente
WHERE c.ID_cliente IS NOT NULL;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-02', 'STAGING', 'Integridad referencial', 'stg_detalle_pedido',
       'Todo detalle apunta a un pedido existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_pedido IS NULL), 0)
FROM jardineria_staging.stg_detalle_pedido c LEFT JOIN jardineria_staging.stg_pedido p ON p.ID_pedido = c.ID_pedido
WHERE c.ID_pedido IS NOT NULL;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-03', 'STAGING', 'Integridad referencial', 'stg_detalle_pedido',
       'Todo detalle apunta a un producto existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_producto IS NULL), 0)
FROM jardineria_staging.stg_detalle_pedido c LEFT JOIN jardineria_staging.stg_producto p ON p.ID_producto = c.ID_producto
WHERE c.ID_producto IS NOT NULL;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-04', 'STAGING', 'Integridad referencial', 'stg_pago',
       'Todo pago apunta a un cliente existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_cliente IS NULL), 0)
FROM jardineria_staging.stg_pago c LEFT JOIN jardineria_staging.stg_cliente p ON p.ID_cliente = c.ID_cliente
WHERE c.ID_cliente IS NOT NULL;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-05', 'STAGING', 'Integridad referencial', 'stg_cliente',
       'Todo cliente tiene representante de ventas existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_empleado IS NULL), 0)
FROM jardineria_staging.stg_cliente c LEFT JOIN jardineria_staging.stg_empleado p ON p.ID_empleado = c.ID_empleado_rep_ventas
WHERE c.ID_empleado_rep_ventas IS NOT NULL;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-06', 'STAGING', 'Integridad referencial', 'stg_empleado',
       'Todo empleado pertenece a una oficina existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_oficina IS NULL), 0)
FROM jardineria_staging.stg_empleado c LEFT JOIN jardineria_staging.stg_oficina p ON p.ID_oficina = c.ID_oficina
WHERE c.ID_oficina IS NOT NULL;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-07', 'STAGING', 'Integridad referencial', 'stg_empleado',
       'Todo jefe informado es un empleado existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.ID_empleado IS NULL), 0)
FROM jardineria_staging.stg_empleado c LEFT JOIN jardineria_staging.stg_empleado p ON p.ID_empleado = c.ID_jefe
WHERE c.ID_jefe IS NOT NULL;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'REF-08', 'STAGING', 'Integridad referencial', 'stg_producto',
       'Todo producto tiene una categoría existente', 'ERROR',
       COUNT(*), COALESCE(SUM(p.Id_Categoria IS NULL), 0)
FROM jardineria_staging.stg_producto c LEFT JOIN jardineria_staging.stg_categoria_producto p ON p.Id_Categoria = c.Categoria
WHERE c.Categoria IS NOT NULL;
