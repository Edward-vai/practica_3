
-- F1. Total de una orden = servicios + repuestos
CREATE OR REPLACE FUNCTION fn_total_orden(p_id_orden INTEGER)
RETURNS NUMERIC(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_servicios NUMERIC(10,2);
    v_repuestos NUMERIC(10,2);
BEGIN
    SELECT COALESCE(SUM(cantidad * precio), 0) INTO v_servicios
    FROM orden_servicio WHERE id_orden = p_id_orden;

    SELECT COALESCE(SUM(cantidad * precio), 0) INTO v_repuestos
    FROM orden_repuesto WHERE id_orden = p_id_orden;

    RETURN v_servicios + v_repuestos;
END;
$$;

-- F2. Cantidad de órdenes atendidas por un mecánico en un rango de fechas
CREATE OR REPLACE FUNCTION fn_ordenes_mecanico(p_id_mecanico INTEGER,
                                               p_desde DATE,
                                               p_hasta DATE)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_cantidad INTEGER;
BEGIN
    IF p_desde > p_hasta THEN
        RAISE EXCEPTION 'La fecha inicial (%) es mayor que la final (%)', p_desde, p_hasta;
    END IF;

    SELECT COUNT(*) INTO v_cantidad
    FROM orden_trabajo
    WHERE id_mecanico = p_id_mecanico
      AND fecha_ingreso BETWEEN p_desde AND p_hasta;

    RETURN v_cantidad;
END;
$$;

-- F3. Historial de un vehículo buscado por su placa (devuelve una tabla)
CREATE OR REPLACE FUNCTION fn_historial_vehiculo(p_placa VARCHAR)
RETURNS TABLE (id_orden INTEGER, fecha DATE, problema VARCHAR,
               mecanico TEXT, estado VARCHAR, total NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT o.id_orden, o.fecha_ingreso, o.problema,
           m.nombres || ' ' || m.apellidos, o.estado, o.total
    FROM orden_trabajo o
    JOIN vehiculo v ON v.id_vehiculo = o.id_vehiculo
    JOIN mecanico m ON m.id_mecanico = o.id_mecanico
    WHERE v.placa = UPPER(TRIM(p_placa))
    ORDER BY o.fecha_ingreso;
END;
$$;

-- F4. Repuestos con stock igual o menor al mínimo (para reponer)
CREATE OR REPLACE FUNCTION fn_repuestos_bajo_stock()
RETURNS TABLE (codigo VARCHAR, nombre VARCHAR, stock INTEGER,
               stock_minimo INTEGER, faltan INTEGER)
LANGUAGE sql
AS $$
    SELECT r.codigo, r.nombre, r.stock, r.stock_minimo,
           (r.stock_minimo - r.stock) AS faltan
    FROM repuesto r
    WHERE r.stock <= r.stock_minimo
    ORDER BY faltan DESC;
$$;

-- F5. Ingresos del taller en un mes (órdenes terminadas o entregadas)
CREATE OR REPLACE FUNCTION fn_ingresos_mes(p_anio INTEGER, p_mes INTEGER)
RETURNS NUMERIC(12,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC(12,2);
BEGIN
    IF p_mes NOT BETWEEN 1 AND 12 THEN
        RAISE EXCEPTION 'Mes no válido: %', p_mes;
    END IF;

    SELECT COALESCE(SUM(total), 0) INTO v_total
    FROM orden_trabajo
    WHERE estado IN ('Terminado', 'Entregado')
      AND EXTRACT(YEAR  FROM fecha_ingreso) = p_anio
      AND EXTRACT(MONTH FROM fecha_ingreso) = p_mes;

    RETURN v_total;
END;
$$;

-- Permisos de ejecución (se quitó a PUBLIC en 05_permisos.sql)
GRANT EXECUTE ON FUNCTION fn_total_orden(INTEGER)                    TO rol_jefe_taller, rol_recepcionista, rol_mecanico, rol_auditor;
GRANT EXECUTE ON FUNCTION fn_ordenes_mecanico(INTEGER, DATE, DATE)   TO rol_jefe_taller, rol_auditor;
GRANT EXECUTE ON FUNCTION fn_historial_vehiculo(VARCHAR)             TO rol_jefe_taller, rol_recepcionista, rol_mecanico, rol_auditor;
GRANT EXECUTE ON FUNCTION fn_repuestos_bajo_stock()                  TO rol_jefe_taller, rol_almacenero, rol_auditor;
GRANT EXECUTE ON FUNCTION fn_ingresos_mes(INTEGER, INTEGER)          TO rol_jefe_taller, rol_auditor;
