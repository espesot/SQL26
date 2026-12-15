## CODERHOUSE

### Practica N 5
### Alumno: Spesot Enzo

#### Analisis Avanzado
>[!important]
**Para la realizacion de esta practica se tomo como base la tabla de base de datos de TIENDA**

Lo primero que se realizo fue definir una **CTE "ventas_mensuales"** de la cual obtemos el **mes y monto por categoria** como se trabajo con la base de **tienda**  se realizaron los **JOIN** correspondientes de **pedido, detalle_pedido, productos y categoria**
```sql
WITH ventas_mensuales AS (
SELECT
	-- Obtenemos mes, categoria y total de ventas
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
```
Se agrupo por mes y categoria desde esta CTE parte la siguiente
**metricas_ventanas** de la cual tomadno los datos de la tabla virtual **ventas_mensuales** creada recientemente obtenemos el **ranking_mensual y total_acumulado**
```sql
metricas_ventanas AS(
	SELECT 
		RANK() OVER(
			PARTITION BY categoria
			ORDER BY total_ventas DESC
		) AS ranking_mensual,
		SUM(total_ventas)OVER(ORDER BY mes_venta) AS total_acumulado
		FROM ventas_mensuales
)
```
Por ultimo hacemos un **SELECT** donde mostramos el **mes - categoria** y con un **CASE** vamos comprarando el **ranking_mensual** con el promedio acumulado y vamos completando la columna de **comparativa** con los valores, **EXSITOS - Bajo el Promedio**
```sql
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
```