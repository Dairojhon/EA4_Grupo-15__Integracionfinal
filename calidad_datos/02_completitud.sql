
SET NAMES utf8mb4;
SET @dq_run = (SELECT MAX(id_ejecucion) FROM jardineria_dq.dq_ejecucion);

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-01', 'STAGING', 'Completitud', 'stg_cliente',
       'ID_cliente no nulo', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_cliente IS NULL), 0)
FROM jardineria_staging.stg_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-02', 'STAGING', 'Completitud', 'stg_cliente',
       'nombre_cliente no nulo ni vacío', 'ERROR',
       COUNT(*), COALESCE(SUM(nombre_cliente IS NULL OR TRIM(nombre_cliente)=''), 0)
FROM jardineria_staging.stg_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-03', 'STAGING', 'Completitud', 'stg_cliente',
       'pais no nulo ni vacío', 'ERROR',
       COUNT(*), COALESCE(SUM(pais IS NULL OR TRIM(pais)=''), 0)
FROM jardineria_staging.stg_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-04', 'STAGING', 'Completitud', 'stg_cliente',
       'ID_empleado_rep_ventas no nulo (el DM lo necesita para dim_empleado)', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_empleado_rep_ventas IS NULL), 0)
FROM jardineria_staging.stg_cliente;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-05', 'STAGING', 'Completitud', 'stg_cliente',
       'limite_credito informado', 'WARN',
       COUNT(*), COALESCE(SUM(limite_credito IS NULL), 0)
FROM jardineria_staging.stg_cliente;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-06', 'STAGING', 'Completitud', 'stg_pedido',
       'ID_pedido no nulo', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_pedido IS NULL), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-07', 'STAGING', 'Completitud', 'stg_pedido',
       'fecha_pedido no nula', 'ERROR',
       COUNT(*), COALESCE(SUM(fecha_pedido IS NULL), 0)
FROM jardineria_staging.stg_pedido;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-08', 'STAGING', 'Completitud', 'stg_pedido',
       'fecha_esperada informada', 'WARN',
       COUNT(*), COALESCE(SUM(fecha_esperada IS NULL), 0)
FROM jardineria_staging.stg_pedido;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-09', 'STAGING', 'Completitud', 'stg_pedido',
       'estado no nulo ni vacío', 'ERROR',
       COUNT(*), COALESCE(SUM(estado IS NULL OR TRIM(estado)=''), 0)
FROM jardineria_staging.stg_pedido;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-10', 'STAGING', 'Completitud', 'stg_pedido',
       'ID_cliente no nulo', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_cliente IS NULL), 0)
FROM jardineria_staging.stg_pedido;

INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-11', 'STAGING', 'Completitud', 'stg_producto',
       'ID_producto no nulo ni vacío', 'ERROR',
       COUNT(*), COALESCE(SUM(ID_producto IS NULL OR TRIM(ID_producto)=''), 0)
FROM jardineria_staging.stg_producto;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-12', 'STAGING', 'Completitud', 'stg_producto',
       'nombre no nulo ni vacío', 'ERROR',
       COUNT(*), COALESCE(SUM(nombre IS NULL OR TRIM(nombre)=''), 0)
FROM jardineria_staging.stg_producto;


INSERT INTO jardineria_dq.dq_resultados (id_ejecucion, id_prueba, capa, dimension, objeto, descripcion, severidad, filas_evaluadas, filas_error)
SELECT @dq_run, 'COM-13', 'STAGING', 'Completitud', 'stg_producto',
       'Categoria no nula', 'ERROR',
       COUNT(*), COALESCE(SUM(Categoria IS NULL), 0)
FROM jardineria_staging.stg_producto;

