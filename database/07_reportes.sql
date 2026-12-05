-- =============================================================
-- 07_reportes.sql   (Proyecto Final)
-- Procedimientos de reportes: resumen de ventas, ventas por dia,
-- platos mas vendidos, insumos consumidos y pedidos detallados.
-- Ejecutar despues de 06_cocina_insumos.sql
-- =============================================================
USE aychabela;

DELIMITER //

DROP PROCEDURE IF EXISTS ReporteResumenVentas //
CREATE PROCEDURE ReporteResumenVentas(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT COUNT(*)                AS total_pedidos,
           IFNULL(SUM(total), 0)   AS total_ventas,
           IFNULL(AVG(total), 0)   AS ticket_promedio
    FROM pedidos
    WHERE DATE(fecha_hora) BETWEEN p_desde AND p_hasta
      AND estado <> 'CANCELADO';
END //

DROP PROCEDURE IF EXISTS ReporteVentasPorDia //
CREATE PROCEDURE ReporteVentasPorDia(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT DATE(fecha_hora)      AS fecha,
           COUNT(*)              AS pedidos,
           IFNULL(SUM(total), 0) AS total
    FROM pedidos
    WHERE DATE(fecha_hora) BETWEEN p_desde AND p_hasta
      AND estado <> 'CANCELADO'
    GROUP BY DATE(fecha_hora)
    ORDER BY fecha;
END //

DROP PROCEDURE IF EXISTS ReportePlatosMasVendidos //
CREATE PROCEDURE ReportePlatosMasVendidos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT pl.nombre                     AS plato,
           IFNULL(c.nombre, 'Sin categoria') AS categoria,
           SUM(d.cantidad)               AS cantidad,
           SUM(d.subtotal)               AS total
    FROM detalle_pedido d
    JOIN pedidos     p  ON p.id  = d.pedido_id
    JOIN platos      pl ON pl.id = d.plato_id
    LEFT JOIN categorias c ON c.id = pl.categoria_id
    WHERE DATE(p.fecha_hora) BETWEEN p_desde AND p_hasta
      AND p.estado <> 'CANCELADO'
    GROUP BY pl.id, pl.nombre, c.nombre
    ORDER BY cantidad DESC;
END //

DROP PROCEDURE IF EXISTS ReporteInsumosConsumidos //
CREATE PROCEDURE ReporteInsumosConsumidos(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT i.nombre        AS insumo,
           i.unidad        AS unidad,
           SUM(mv.cantidad) AS consumido,
           i.stock         AS stock_actual,
           i.stock_minimo  AS stock_minimo
    FROM movimiento_insumo mv
    JOIN insumos i ON i.id = mv.insumo_id
    WHERE mv.tipo = 'SALIDA'
      AND DATE(mv.fecha_hora) BETWEEN p_desde AND p_hasta
    GROUP BY i.id, i.nombre, i.unidad, i.stock, i.stock_minimo
    ORDER BY consumido DESC;
END //

DROP PROCEDURE IF EXISTS ReportePedidosDetallado //
CREATE PROCEDURE ReportePedidosDetallado(IN p_desde DATE, IN p_hasta DATE)
BEGIN
    SELECT p.id,
           p.fecha_hora,
           m.numero AS mesa_numero,
           u.nombre AS usuario_nombre,
           p.estado,
           p.total
    FROM pedidos p
    JOIN mesas    m ON m.id = p.mesa_id
    JOIN usuarios u ON u.id = p.usuario_id
    WHERE DATE(p.fecha_hora) BETWEEN p_desde AND p_hasta
    ORDER BY p.fecha_hora;
END //

DELIMITER ;
