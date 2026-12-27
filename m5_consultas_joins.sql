-- m5_consultas_joins.sql
-- Pre-entrega 5: consultas con JOINs sobre Ventas_Tech_DB (SQL Server)

USE Ventas_Tech_DB;


-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: una fila por venta con el nombre del cliente, su ciudad, el producto y su categoría.
-- Es la fuente de datos principal para Power BI. La ciudad sirve para agrupar y la categoría para filtrar.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                         AS cliente,
    c.ciudad,
    p.nombre_producto                AS producto,
    cat.nombre_categoria             AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario   AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  p   ON v.id_producto  = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: salen las 10 ventas, así que ninguna se pierde en el cruce. Computación explica
-- 4.950 de los 6.444 facturados (77%) y Buenos Aires es la ciudad que más compra (2.640).


-- Casos sin ventas
-- Con los datos del M3 todos los clientes y productos tienen ventas, así que agrego
-- 2 clientes y 1 producto que nunca se vendieron. Los DELETE hacen que el script se pueda
-- correr más de una vez sin errores de clave repetida.
DELETE FROM clientes  WHERE id_cliente  IN (6, 7);
DELETE FROM productos WHERE id_producto = 7;

INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
  (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (7, 'Webcam HD', 2, 65.00, 25, 1);


-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_cliente IS NULL;
-- Hallazgo: 2 de los 7 clientes registrados nunca compraron (Julián Ortiz y Sofía Paz). Se
-- registraron el 20 y el 22 de marzo, así que CRM puede escribirles ahora con una oferta de primera compra.


-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: encontrar artículos del catálogo sin movimiento, para que producto decida qué hacer.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v      ON p.id_producto  = v.id_producto
LEFT JOIN categorias cat ON p.id_categoria = cat.id_categoria
WHERE v.id_producto IS NULL;
-- Hallazgo: 1 de los 7 productos no tiene ninguna venta: la Webcam HD (Accesorios, $65, con 25 en stock).
-- Producto tendría que revisar si es un tema de precio o de visibilidad antes de seguir comprando stock.


-- Consulta 4: Consolidado por origen (UNION ALL)
-- Propósito: comparar lo facturado en las dos mitades de marzo. Mi esquema no tiene una columna
-- de canal ni de sucursal, así que separo las ventas por período y el origen es un valor fijo
-- que escribo en cada SELECT.
SELECT origen, SUM(total) AS total_origen
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Primera mitad (hasta el 10/03)' AS origen
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Segunda mitad (desde el 11/03)' AS origen
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY origen;
-- Hallazgo: la primera mitad factura 3.620 y la segunda 2.824, un 22% menos con la misma cantidad de ventas
-- (5 y 5). La diferencia se explica por la venta de 2 laptops del 5 de marzo, que sola suma 2.400.
