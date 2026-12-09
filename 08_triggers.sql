CREATE OR REPLACE FUNCTION tf_normalizar_placa()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.placa := UPPER(REPLACE(TRIM(NEW.placa), ' ', ''));
    NEW.marca := INITCAP(TRIM(NEW.marca));

    IF NEW.placa !~ '^[0-9]{3,4}-[A-Z]{3}$' THEN
        RAISE EXCEPTION 'Placa no válida: %. Formato esperado: 1234-ABC', NEW.placa;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_normalizar_placa
BEFORE INSERT OR UPDATE ON vehiculo
FOR EACH ROW EXECUTE FUNCTION tf_normalizar_placa();

-- ---------------------------------------------------------------------
-- T2. BEFORE INSERT en ORDEN_REPUESTO: valida la orden y el stock, y pone
--     el precio del catálogo (el usuario no puede inventar el precio)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION tf_validar_repuesto()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
DECLARE
    v_estado VARCHAR(15);
    v_stock  INTEGER;
    v_precio NUMERIC(10,2);
BEGIN
    SELECT estado INTO v_estado FROM orden_trabajo WHERE id_orden = NEW.id_orden;
    IF v_estado IN ('Terminado', 'Entregado') THEN
        RAISE EXCEPTION 'La orden % ya está %, no se le pueden agregar repuestos',
                        NEW.id_orden, v_estado;
    END IF;

    SELECT stock, precio INTO v_stock, v_precio
    FROM repuesto WHERE id_repuesto = NEW.id_repuesto;

    IF NEW.cantidad > v_stock THEN
        RAISE EXCEPTION 'Stock insuficiente del repuesto %: hay %, se piden %',
                        NEW.id_repuesto, v_stock, NEW.cantidad;
    END IF;

    NEW.precio := v_precio;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validar_repuesto
BEFORE INSERT ON orden_repuesto
FOR EACH ROW EXECUTE FUNCTION tf_validar_repuesto();

-- ---------------------------------------------------------------------
-- T3. AFTER INSERT/DELETE en ORDEN_REPUESTO: descuenta (o devuelve) el stock
--     y actualiza el total de la orden
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION tf_descontar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE repuesto SET stock = stock - NEW.cantidad WHERE id_repuesto = NEW.id_repuesto;
        UPDATE orden_trabajo SET total = fn_total_orden(NEW.id_orden) WHERE id_orden = NEW.id_orden;
        RETURN NEW;
    ELSE  -- DELETE: el repuesto vuelve al almacén
        UPDATE repuesto SET stock = stock + OLD.cantidad WHERE id_repuesto = OLD.id_repuesto;
        UPDATE orden_trabajo SET total = fn_total_orden(OLD.id_orden) WHERE id_orden = OLD.id_orden;
        RETURN OLD;
    END IF;
END;
$$;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT OR DELETE ON orden_repuesto
FOR EACH ROW EXECUTE FUNCTION tf_descontar_stock();

-- ---------------------------------------------------------------------
-- T4. AFTER INSERT/UPDATE/DELETE en ORDEN_SERVICIO: recalcula el total
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION tf_total_servicio()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
DECLARE
    v_id_orden INTEGER;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_id_orden := OLD.id_orden;
    ELSE
        v_id_orden := NEW.id_orden;
    END IF;

    UPDATE orden_trabajo SET total = fn_total_orden(v_id_orden) WHERE id_orden = v_id_orden;
    RETURN NULL;   -- en un trigger AFTER el valor devuelto se ignora
END;
$$;

CREATE TRIGGER trg_total_servicio
AFTER INSERT OR UPDATE OR DELETE ON orden_servicio
FOR EACH ROW EXECUTE FUNCTION tf_total_servicio();

-- ---------------------------------------------------------------------
-- T5. AFTER INSERT/UPDATE/DELETE en REPUESTO: auditoría en la bitácora
--     (quién cambió el precio o el stock, cuándo y de cuánto a cuánto)
-- ---------------------------------------------------------------------
-- Este trigger NO usa SECURITY DEFINER para que CURRENT_USER sea el usuario
-- que hizo el cambio; por eso los roles que modifican repuestos pueden
-- insertar en la bitácora (pero no leerla ni borrarla).
GRANT INSERT ON bitacora TO rol_almacenero;
GRANT USAGE ON SEQUENCE bitacora_id_bitacora_seq TO rol_almacenero;

CREATE OR REPLACE FUNCTION tf_auditoria_repuesto()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO bitacora (tabla, operacion, id_registro, detalle, usuario)
        VALUES ('repuesto', 'INSERT', NEW.id_repuesto,
                'Nuevo repuesto ' || NEW.codigo || ' - ' || NEW.nombre, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO bitacora (tabla, operacion, id_registro, detalle, usuario)
        VALUES ('repuesto', 'UPDATE', NEW.id_repuesto,
                NEW.codigo || ': precio ' || OLD.precio || ' -> ' || NEW.precio ||
                ', stock ' || OLD.stock || ' -> ' || NEW.stock, CURRENT_USER);
        RETURN NEW;
    ELSE
        INSERT INTO bitacora (tabla, operacion, id_registro, detalle, usuario)
        VALUES ('repuesto', 'DELETE', OLD.id_repuesto,
                'Se eliminó el repuesto ' || OLD.codigo || ' - ' || OLD.nombre, CURRENT_USER);
        RETURN OLD;
    END IF;
END;
$$;

CREATE TRIGGER trg_auditoria_repuesto
AFTER INSERT OR UPDATE OR DELETE ON repuesto
FOR EACH ROW EXECUTE FUNCTION tf_auditoria_repuesto();

-- Ver los triggers creados
SELECT trigger_name AS trigger, event_object_table AS tabla,
       action_timing AS momento,
       string_agg(event_manipulation, ', ') AS eventos
FROM information_schema.triggers
WHERE trigger_schema = 'public'
GROUP BY trigger_name, event_object_table, action_timing
ORDER BY tabla, trigger;
