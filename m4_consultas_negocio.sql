-- m4_consultas_negocio.sql
-- Pre-entrega 4: consultas de negocio sobre Ventas_Tech_DB (SQL Server)

USE Ventas_Tech_DB;


-- === CONSULTA 1: resumen ejecutivo mensual ===
-- Total facturado, cantidad de pedidos y ticket promedio por mes.
-- El total de cada venta es cantidad * precio_unitario.

SELECT
    MONTH(fecha_venta)                  AS mes,
    SUM(cantidad * precio_unitario)     AS total_facturado,
    COUNT(*)                            AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)     AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta);
-- Devuelve una sola fila porque todas las ventas son de marzo de 2024.


-- === CONSULTA 2: ranking de productos ===
-- Top 5 de productos por total facturado, con las unidades vendidas.

SELECT TOP 5
    id_producto,
    SUM(cantidad)                       AS unidades_vendidas,
    SUM(cantidad * precio_unitario)     AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- === CONSULTA 3: clientes recurrentes ===
-- Clientes con mas de un pedido, con la cantidad de pedidos y lo que gastaron.

SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- === CONSULTA 4: productos por encima o por debajo del promedio ===
-- Primero se calcula el total por producto (WITH) y despues se compara cada
-- total contra el promedio de esos totales, no contra el promedio de las filas.

WITH total_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM total_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM total_por_producto
ORDER BY total_facturado DESC;


-- === HALLAZGOS ===
-- 1. El producto 1 concentra el 55,9% de la facturacion (3.600 de 6.444).
--    Junto con el producto 3 llegan al 76,8%.
-- 2. El producto 2 es el que mas unidades vendio (13), pero solo factura 364,
--    el 5,6% del total. Mucho volumen, poco dinero.
-- 3. Los 5 clientes compraron 2 veces cada uno. El cliente 1 es el que mas gasto:
--    2.640, el 41% de todo lo facturado.
