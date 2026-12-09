
-- P1. Abrir una orden de trabajo para un vehículo (devuelve el número de orden)
CREATE OR REPLACE PROCEDURE sp_abrir_orden(IN p_placa VARCHAR,
                                           IN p_id_mecanico INTEGER,
                                           IN p_kilometraje INTEGER,
                                           IN p_problema VARCHAR,
                                           INOUT p_id_orden INTEGER DEFAULT NULL)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_vehiculo INTEGER;
BEGIN
    SELECT id_vehiculo INTO v_id_vehiculo
    FROM vehiculo WHERE placa = UPPER(TRIM(p_placa));

    IF v_id_vehiculo IS NULL THEN
        RAISE EXCEPTION 'No existe un vehículo con placa %', p_placa;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM mecanico WHERE id_mecanico = p_id_mecanico AND activo) THEN
        RAISE EXCEPTION 'El mecánico % no existe o no está activo', p_id_mecanico;
    END IF;

    INSERT INTO orden_trabajo (id_vehiculo, id_mecanico, kilometraje, problema)
    VALUES (v_id_vehiculo, p_id_mecanico, p_kilometraje, p_problema)
    RETURNING id_orden INTO p_id_orden;

    RAISE NOTICE 'Orden % abierta para el vehículo %', p_id_orden, UPPER(p_placa);
END;
$$;

-- P2. Agregar un servicio (mano de obra) a una orden con el precio del catálogo
CREATE OR REPLACE PROCEDURE sp_agregar_servicio(IN p_id_orden INTEGER,
                                                IN p_id_servicio INTEGER,
                                                IN p_cantidad INTEGER DEFAULT 1)
LANGUAGE plpgsql
AS $$
DECLARE
    v_precio NUMERIC(10,2);
BEGIN
    SELECT precio INTO v_precio FROM servicio WHERE id_servicio = p_id_servicio;
    IF v_precio IS NULL THEN
        RAISE EXCEPTION 'El servicio % no existe', p_id_servicio;
    END IF;

    INSERT INTO orden_servicio (id_orden, id_servicio, cantidad, precio)
    VALUES (p_id_orden, p_id_servicio, p_cantidad, v_precio)
    ON CONFLICT (id_orden, id_servicio)
    DO UPDATE SET cantidad = orden_servicio.cantidad + EXCLUDED.cantidad;

    UPDATE orden_trabajo SET estado = 'En proceso'
    WHERE id_orden = p_id_orden AND estado = 'Pendiente';
END;
$$;

-- P3. Agregar un repuesto a una orden (el precio y el stock los controlan los triggers)
CREATE OR REPLACE PROCEDURE sp_agregar_repuesto(IN p_id_orden INTEGER,
                                                IN p_codigo VARCHAR,
                                                IN p_cantidad INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_repuesto INTEGER;
BEGIN
    SELECT id_repuesto INTO v_id_repuesto FROM repuesto WHERE codigo = p_codigo;
    IF v_id_repuesto IS NULL THEN
        RAISE EXCEPTION 'No existe el repuesto con código %', p_codigo;
    END IF;

    -- precio en 0.01 como valor provisional: el trigger lo reemplaza por el del catálogo
    INSERT INTO orden_repuesto (id_orden, id_repuesto, cantidad, precio)
    VALUES (p_id_orden, v_id_repuesto, p_cantidad, 0.01);
END;
$$;

-- P4. Cerrar una orden: recalcula el total y la marca como Terminado
CREATE OR REPLACE PROCEDURE sp_cerrar_orden(IN p_id_orden INTEGER,
                                            INOUT p_total NUMERIC DEFAULT NULL)
LANGUAGE plpgsql
SECURITY DEFINER          -- el mecánico no tiene permiso sobre la columna total;
SET search_path = public  -- el procedimiento la actualiza con los permisos de su dueño
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM orden_trabajo WHERE id_orden = p_id_orden) THEN
        RAISE EXCEPTION 'La orden % no existe', p_id_orden;
    END IF;

    p_total := fn_total_orden(p_id_orden);

    IF p_total = 0 THEN
        RAISE EXCEPTION 'La orden % no tiene servicios ni repuestos, no se puede cerrar', p_id_orden;
    END IF;

    UPDATE orden_trabajo
    SET estado = 'Terminado', total = p_total, fecha_salida = CURRENT_DATE
    WHERE id_orden = p_id_orden;
END;
$$;

-- P5. Reponer stock de un repuesto (compra al proveedor), con transacción
CREATE OR REPLACE PROCEDURE sp_reponer_stock(IN p_codigo VARCHAR,
                                             IN p_cantidad INTEGER,
                                             IN p_nuevo_precio NUMERIC DEFAULT NULL)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad a reponer debe ser mayor a 0';
    END IF;

    UPDATE repuesto
    SET stock  = stock + p_cantidad,
        precio = COALESCE(p_nuevo_precio, precio)
    WHERE codigo = p_codigo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el repuesto con código %', p_codigo;
    END IF;

    COMMIT;   -- un procedimiento (a diferencia de una función) puede confirmar la transacción
END;
$$;

-- Permisos de ejecución
GRANT EXECUTE ON PROCEDURE sp_abrir_orden(VARCHAR, INTEGER, INTEGER, VARCHAR, INTEGER) TO rol_jefe_taller, rol_recepcionista;
GRANT EXECUTE ON PROCEDURE sp_agregar_servicio(INTEGER, INTEGER, INTEGER)              TO rol_jefe_taller, rol_mecanico;
GRANT EXECUTE ON PROCEDURE sp_agregar_repuesto(INTEGER, VARCHAR, INTEGER)              TO rol_jefe_taller, rol_mecanico;
GRANT EXECUTE ON PROCEDURE sp_cerrar_orden(INTEGER, NUMERIC)                           TO rol_jefe_taller, rol_mecanico;
GRANT EXECUTE ON PROCEDURE sp_reponer_stock(VARCHAR, INTEGER, NUMERIC)                 TO rol_jefe_taller, rol_almacenero;
