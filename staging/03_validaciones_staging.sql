-- 1. Se revisa que coincida el numero de registros entre la bd original y la staging
SELECT 'oficina' AS tabla,
       (SELECT COUNT(*) FROM jardineria.oficina) AS origen,
       (SELECT COUNT(*) FROM stg_oficina) AS staging,
       (SELECT COUNT(*) FROM jardineria.oficina) - (SELECT COUNT(*) FROM stg_oficina) AS diferencia
UNION ALL SELECT 'empleado',
       (SELECT COUNT(*) FROM jardineria.empleado), (SELECT COUNT(*) FROM stg_empleado),
       (SELECT COUNT(*) FROM jardineria.empleado) - (SELECT COUNT(*) FROM stg_empleado)
UNION ALL SELECT 'categoria_producto',
       (SELECT COUNT(*) FROM jardineria.Categoria_producto), (SELECT COUNT(*) FROM stg_categoria_producto),
       (SELECT COUNT(*) FROM jardineria.Categoria_producto) - (SELECT COUNT(*) FROM stg_categoria_producto)
UNION ALL SELECT 'cliente',
       (SELECT COUNT(*) FROM jardineria.cliente), (SELECT COUNT(*) FROM stg_cliente),
       (SELECT COUNT(*) FROM jardineria.cliente) - (SELECT COUNT(*) FROM stg_cliente)
UNION ALL SELECT 'pedido',
       (SELECT COUNT(*) FROM jardineria.pedido), (SELECT COUNT(*) FROM stg_pedido),
       (SELECT COUNT(*) FROM jardineria.pedido) - (SELECT COUNT(*) FROM stg_pedido)
UNION ALL SELECT 'producto',
       (SELECT COUNT(*) FROM jardineria.producto), (SELECT COUNT(*) FROM stg_producto),
       (SELECT COUNT(*) FROM jardineria.producto) - (SELECT COUNT(*) FROM stg_producto)
UNION ALL SELECT 'detalle_pedido',
       (SELECT COUNT(*) FROM jardineria.detalle_pedido), (SELECT COUNT(*) FROM stg_detalle_pedido),
       (SELECT COUNT(*) FROM jardineria.detalle_pedido) - (SELECT COUNT(*) FROM stg_detalle_pedido)
UNION ALL SELECT 'pago',
       (SELECT COUNT(*) FROM jardineria.pago), (SELECT COUNT(*) FROM stg_pago),
       (SELECT COUNT(*) FROM jardineria.pago) - (SELECT COUNT(*) FROM stg_pago);

-- 2 Se valida que los valores sean iguales
SELECT 'total pagos' AS control,
       (SELECT SUM(total) FROM jardineria.pago) AS origen,
       (SELECT SUM(total) FROM stg_pago) AS staging,
       (SELECT SUM(total) FROM jardineria.pago) - (SELECT SUM(total) FROM stg_pago) AS diferencia
UNION ALL SELECT 'ventas (cantidad x precio)',
       (SELECT SUM(cantidad * precio_unidad) FROM jardineria.detalle_pedido),
       (SELECT SUM(cantidad * precio_unidad) FROM stg_detalle_pedido),
       (SELECT SUM(cantidad * precio_unidad) FROM jardineria.detalle_pedido)
       - (SELECT SUM(cantidad * precio_unidad) FROM stg_detalle_pedido)
UNION ALL SELECT 'valor inventario',
       (SELECT SUM(cantidad_en_stock * precio_venta) FROM jardineria.producto),
       (SELECT SUM(cantidad_en_stock * precio_venta) FROM stg_producto),
       (SELECT SUM(cantidad_en_stock * precio_venta) FROM jardineria.producto)
       - (SELECT SUM(cantidad_en_stock * precio_venta) FROM stg_producto)
UNION ALL SELECT 'limite de credito',
       (SELECT SUM(limite_credito) FROM jardineria.cliente),
       (SELECT SUM(limite_credito) FROM stg_cliente),
       (SELECT SUM(limite_credito) FROM jardineria.cliente)
       - (SELECT SUM(limite_credito) FROM stg_cliente);


-- 4 revisar que no hayan duplicados
SELECT 'cliente duplicado' AS control, COUNT(*) AS filas FROM
  (SELECT ID_cliente FROM stg_cliente GROUP BY ID_cliente HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'pedido duplicado', COUNT(*) FROM
  (SELECT ID_pedido FROM stg_pedido GROUP BY ID_pedido HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'producto duplicado', COUNT(*) FROM
  (SELECT ID_producto FROM stg_producto GROUP BY ID_producto HAVING COUNT(*) > 1) t;

-- 5 revisar historial
SELECT * FROM etl_control_carga ORDER BY id_lote DESC;