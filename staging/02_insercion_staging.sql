INSERT INTO etl_control_carga (fecha_inicio, estado) VALUES (NOW(), 'EN_PROCESO');
SET @lote = LAST_INSERT_ID();

TRUNCATE TABLE stg_detalle_pedido;
TRUNCATE TABLE stg_pago;
TRUNCATE TABLE stg_pedido;
TRUNCATE TABLE stg_producto;
TRUNCATE TABLE stg_categoria_producto;
TRUNCATE TABLE stg_cliente;
TRUNCATE TABLE stg_empleado;
TRUNCATE TABLE stg_oficina;

INSERT INTO stg_oficina (ID_oficina, Descripcion, ciudad, pais, region, id_lote)
SELECT ID_oficina, Descripcion, ciudad, pais, region, @lote
FROM jardineria.oficina;

INSERT INTO stg_empleado
  (ID_empleado, nombre, apellido1, apellido2, ID_oficina, ID_jefe, puesto, id_lote)
SELECT ID_empleado, nombre, apellido1, apellido2, ID_oficina, ID_jefe, puesto, @lote
FROM jardineria.empleado;

INSERT INTO stg_categoria_producto (Id_Categoria, Desc_Categoria, id_lote)
SELECT Id_Categoria, Desc_Categoria, @lote
FROM jardineria.Categoria_producto;

INSERT INTO stg_cliente
  (ID_cliente, nombre_cliente, ciudad, region, pais,
   ID_empleado_rep_ventas, limite_credito, id_lote)
SELECT ID_cliente, nombre_cliente, ciudad, region, pais,
       ID_empleado_rep_ventas, limite_credito, @lote
FROM jardineria.cliente;

INSERT INTO stg_pedido
  (ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, ID_cliente, id_lote)
SELECT ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, ID_cliente, @lote
FROM jardineria.pedido;

INSERT INTO stg_producto
  (ID_producto, nombre, Categoria, proveedor, cantidad_en_stock,
   precio_venta, precio_proveedor, id_lote)
SELECT ID_producto, nombre, Categoria, proveedor, cantidad_en_stock,
       precio_venta, precio_proveedor, @lote
FROM jardineria.producto;

INSERT INTO stg_detalle_pedido
  (ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, id_lote)
SELECT ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, @lote
FROM jardineria.detalle_pedido;

INSERT INTO stg_pago (ID_cliente, forma_pago, id_transaccion, fecha_pago, total, id_lote)
SELECT ID_cliente, forma_pago, id_transaccion, fecha_pago, total, @lote
FROM jardineria.pago;

UPDATE etl_control_carga
   SET fecha_fin = NOW(), estado = 'OK'
 WHERE id_lote = @lote;