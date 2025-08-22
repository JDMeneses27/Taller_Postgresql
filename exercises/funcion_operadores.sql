-- Active: 1755689886103@@127.0.0.1@5433@miscompras@miscompras

SELECT * 
FROM miscompras.compras_productos cp
JOIN miscompras.productos p USING(id_producto)
LIMIT 10;

SELECT p.id_producto, p.nombre,
    SUM(cp.cantidad) AS unidades,
    SUM(cp.total) AS ingreso_total
FROM miscompras.compras_productos cp
JOIN miscompras.productos p USING(id_producto)
GROUP BY p.id_producto, p.nombre
ORDER BY unidades DESC
LIMIT 10;

SELECT ROUND(AVG(t.total_compra), 2) AS promedio_compra,
PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY t.total_compra) AS mediana
FROM (
    SELECT c.id_compra, SUM(cp.total) AS total_compra
    FROM miscompras.compras c
    JOIN miscompras.compras_productos cp USING(id_compra)
    GROUP BY c.id_compra
) t;

SELECT cl.id, cl.nombre || ' ' || cl.apellidos AS cliente,
    COUNT(DISTINCT c.id_compra) AS compras,
    SUM(cp.total) AS gasto_total,
    RANK() OVER(ORDER BY SUM(cp.total) DESC) AS ranking_gasto
FROM miscompras.clientes cl
JOIN miscompras.compras c ON cl.id = c.id_cliente
JOIN miscompras.compras_productos cp USING(id_compra)
GROUP BY cl.id, cliente
ORDER BY ranking_gasto;

WITH t AS (
    SELECT 
        c.id_compra, c.fecha::date AS dia,
        SUM(cp.total) AS total_compra
    FROM miscompras.compras c
    JOIN miscompras.compras_productos cp USING(id_compra)
    GROUP BY c.id_compra, c.fecha::date
)
SELECT dia,
    COUNT(*) AS numero_compras,
    ROUND(AVG(total_compra), 2) AS promedio,
    SUM(total_compra) AS total_dia
FROM t
GROUP BY dia
ORDER BY dia;

SELECT p.id_producto, p.nombre, p.precio_venta, p.cantidad_stock
FROM miscompras.productos p
WHERE p.estado = 1
    AND p.cantidad_stock > 0
    AND p.nombre ILIKE 'caf%';

CREATE OR REPLACE FUNCTION miscompras.fn_total_compra(p_id_compra INT)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
DECLARE v_total NUMERIC(16,2);
BEGIN
    SELECT COALESCE(SUM(total), 0)
    INTO v_total
    FROM miscompras.compras_productos
    WHERE id_compra = p_id_compra;

    RETURN v_total;
END;
$$;
SELECT miscompras.fn_total_compra(1);

SELECT nombre, miscompras.fn_to_money(precio_venta) AS precio
FROM miscompras.productos;

CREATE OR REPLACE FUNCTION miscompras.fn_to_money(p_numeric NUMERIC)
RETURNS VARCHAR LANGUAGE plpgsql AS $$
DECLARE valor VARCHAR(255);
BEGIN
    SELECT CONCAT('$ ', TO_CHAR(p_numeric, 'FM999G999G999D00'))
    INTO valor;

    RETURN valor;
END;
$$;