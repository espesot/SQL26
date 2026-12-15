WITH ventas_mensuales AS (
SELECT 
	DATE_TRUNC('MONTH', pe.fecha_pedido) AS mes_venta,
	ca.nombre_categoria as categoria,
	SUM(total) AS total_ventas
	FROM pedidos AS pe
	INNER JOIN detalle_pedidos AS dp
		ON pe.pedido_id = dp.pedido_id
	INNER JOIN productos AS pr
		ON dp.producto_id = pr.producto_id
	INNER JOIN categorias AS ca
		ON pr.categoria_id = ca.categoria_id
	GROUP BY mes_venta,categoria
),
metricas_ventanas AS(
	SELECT 
		RANK() OVER(
			PARTITION BY categoria
			ORDER BY total_ventas DESC
		) AS ranking_mensual,
		SUM(total_ventas)OVER(ORDER BY mes_venta) AS total_acumulado
		FROM ventas_mensuales
)
SELECT
	mes_venta,
	categoria,
	CASE 
		WHEN ranking_mensual > (total_acumulado/total_ventas) THEN 'EXITOSO'
		WHEN ranking_mensual < (total_acumulado/total_ventas) THEN 'Bajo el promedio'
		ELSE '-'
		END AS comparativa
FROM metricas_ventanas, ventas_mensuales
GROUP BY mes_venta,categoria,comparativa
ORDER BY mes_venta;