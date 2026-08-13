USE Ventas_Tech_DB

-- AGREGAMOS DATOS FALTANTES PARA LA ACTIVIDAD, DESIGNAMOS VALOR A ESOS DATOS. -- 

-- 1. Agregamos la columna segmento
ALTER TABLE territorio
ADD segmento VARCHAR(50) NULL;

UPDATE territorio SET segmento = 'Corporativo' WHERE id_territorio = 1;
UPDATE territorio SET segmento = 'Pyme' WHERE id_territorio = 2;

ALTER TABLE territorio
ALTER COLUMN segmento VARCHAR(50) NULL;

-- 2. Agregamos la columna canal
ALTER TABLE ventas
ADD canal VARCHAR(50) NULL;

UPDATE ventas SET canal = 'Tienda fisica' WHERE id_territorio = 1;
UPDATE ventas SET canal = 'Online' WHERE id_territorio = 2;

ALTER TABLE territorio
ALTER COLUMN segmento VARCHAR(50) NULL;


-- Consulta 1 — Vista base del proyecto (INNER JOIN) 
-- Combiná ventas, clientes, productos y territorios para obtener en una sola fila: 
-- fecha, nombre del cliente, segmento, región, nombre del producto, categoría, cantidad, precio unitario, total de venta y canal. 
SELECT 
    v.fecha_venta AS fecha,
    c.nombre AS nombre_cliente,
    t.segmento,                      
    t.region,                        
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta,
    v.canal
FROM dbo.ventas v
INNER JOIN dbo.clientes c 
    ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos p 
    ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias cat 
    ON p.id_categoria = cat.id_categoria
INNER JOIN dbo.territorio t 
    ON v.id_territorio = t.id_territorio;

-- Consulta 2 — Clientes sin ventas (LEFT JOIN) 
-- Identificá clientes registrados que aún no han realizado ninguna compra. 
-- Mostrá su nombre, email y fecha de registro. Usá WHERE ... IS NULL para aislar los casos.

SELECT 
    c.nombre, 
    c.email, 
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Consulta 3 — Productos sin ventas (LEFT JOIN) 
-- Identificá productos del catálogo que no tienen ninguna venta registrada. 
-- Mostrá nombre del producto, categoría y precio. Usá WHERE ... IS NULL.
SELECT * FROM ventas
SELECT * FROM productos

SELECT
    p.nombre_producto,
    p.id_categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_producto IS NULL;

-- Consulta 4 — Consolidado por canal (UNION ALL) 
-- Usá UNION ALL para combinar en un solo resultado las ventas Online y Presencial, 
-- agregando una columna canal que identifique el origen de cada fila. Al final calculá el total por canal con un GROUP BY.
SELECT * FROM ventas

SELECT 
    consolidado.canal,
    SUM(consolidado.cantidad * consolidado.precio_unitario) AS total_ventas
FROM (
    SELECT canal, cantidad, precio_unitario
    FROM ventas
    WHERE canal = 'Online'

    UNION ALL

    SELECT canal, cantidad, precio_unitario
    FROM ventas
    WHERE canal = 'Tienda fisica'
) AS consolidado
GROUP BY consolidado.canal; 



