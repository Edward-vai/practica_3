
-- Punto de partida: nadie que no sea dueño puede tocar nada
REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Todos los roles pueden conectarse a la base y usar el esquema
GRANT CONNECT ON DATABASE taller_mecanico_db
      TO rol_jefe_taller, rol_recepcionista, rol_mecanico, rol_almacenero, rol_auditor;
GRANT USAGE ON SCHEMA public
      TO rol_jefe_taller, rol_recepcionista, rol_mecanico, rol_almacenero, rol_auditor;

-- ---------------------------------------------------------------------
-- CONFIGURACIÓN 1: ADMINISTRADOR -> todos los privilegios
-- ---------------------------------------------------------------------
GRANT ALL PRIVILEGES ON ALL TABLES    IN SCHEMA public TO rol_jefe_taller;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO rol_jefe_taller;
GRANT CREATE ON SCHEMA public TO rol_jefe_taller;

-- ---------------------------------------------------------------------
-- CONFIGURACIÓN 2: RECEPCIONISTA -> registra clientes, vehículos y órdenes,
-- pero NO puede borrar clientes ni ver la bitácora
-- ---------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON cliente, vehiculo, orden_trabajo TO rol_recepcionista;
GRANT SELECT ON mecanico, servicio, repuesto TO rol_recepcionista;
GRANT USAGE ON SEQUENCE cliente_id_cliente_seq, vehiculo_id_vehiculo_seq,
                        orden_trabajo_id_orden_seq TO rol_recepcionista;
REVOKE DELETE ON cliente FROM rol_recepcionista;      -- un cliente no se borra

-- ---------------------------------------------------------------------
-- CONFIGURACIÓN 3: MECÁNICO -> registra servicios y repuestos usados y solo
-- puede cambiar el ESTADO y la fecha de salida de la orden (permiso por columna)
-- ---------------------------------------------------------------------
GRANT SELECT ON vehiculo, servicio, repuesto, orden_trabajo TO rol_mecanico;
GRANT UPDATE (estado, fecha_salida) ON orden_trabajo TO rol_mecanico;
GRANT SELECT, INSERT, UPDATE ON orden_servicio, orden_repuesto TO rol_mecanico;

-- ---------------------------------------------------------------------
-- CONFIGURACIÓN 4: ALMACENERO -> maneja el inventario de repuestos,
-- pero se le QUITA el permiso de borrar repuestos
-- ---------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON repuesto TO rol_almacenero;
GRANT USAGE ON SEQUENCE repuesto_id_repuesto_seq TO rol_almacenero;
GRANT SELECT ON orden_repuesto TO rol_almacenero;
REVOKE DELETE ON repuesto FROM rol_almacenero;

-- ---------------------------------------------------------------------
-- CONFIGURACIÓN 5: AUDITOR -> solo lectura de todo; se le quita la
-- lectura de datos personales del cliente (teléfono y dirección)
-- ---------------------------------------------------------------------
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_auditor;
REVOKE SELECT ON cliente FROM rol_auditor;
GRANT SELECT (id_cliente, ci, nombres, apellidos, fecha_registro) ON cliente TO rol_auditor;

-- Funciones y procedimientos (se crean en 06 y 07): por defecto PostgreSQL
-- deja ejecutarlas a todos; se quita ese permiso y se da solo a quien lo necesita
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- Ver los permisos asignados por tabla
SELECT grantee AS rol, table_name AS tabla,
       string_agg(privilege_type, ', ' ORDER BY privilege_type) AS permisos
FROM information_schema.role_table_grants
WHERE grantee LIKE 'rol_%'
GROUP BY grantee, table_name
ORDER BY grantee, table_name;
