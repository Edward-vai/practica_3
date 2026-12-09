
-- ejecución anterior se eliminan primero.
DO $$
DECLARE
    v_nombre TEXT;
BEGIN
    FOREACH v_nombre IN ARRAY ARRAY['usr_jefe_taller', 'usr_recepcion', 'usr_mecanico',
                                    'usr_almacen', 'usr_auditor',
                                    'rol_jefe_taller', 'rol_recepcionista', 'rol_mecanico',
                                    'rol_almacenero', 'rol_auditor']
    LOOP
        IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = v_nombre) THEN
            EXECUTE format('DROP OWNED BY %I', v_nombre);
            EXECUTE format('DROP ROLE %I', v_nombre);
        END IF;
    END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- 5 ROLES (grupos, sin permiso de iniciar sesión)
-- ---------------------------------------------------------------------
CREATE ROLE rol_jefe_taller NOLOGIN;  -- control total del taller
CREATE ROLE rol_recepcionista NOLOGIN;  -- atiende clientes y abre órdenes
CREATE ROLE rol_mecanico      NOLOGIN;  -- registra los trabajos realizados
CREATE ROLE rol_almacenero    NOLOGIN;  -- maneja el inventario de repuestos
CREATE ROLE rol_auditor       NOLOGIN;  -- solo consulta y revisa la bitácora

COMMENT ON ROLE rol_jefe_taller IS 'Dueño o jefe del taller: acceso total';
COMMENT ON ROLE rol_recepcionista IS 'Registra clientes, vehículos y órdenes de trabajo';
COMMENT ON ROLE rol_mecanico      IS 'Agrega servicios y repuestos a las órdenes';
COMMENT ON ROLE rol_almacenero    IS 'Administra los repuestos y su stock';
COMMENT ON ROLE rol_auditor       IS 'Solo lectura y revisión de la bitácora';

-- ---------------------------------------------------------------------
-- 5 USUARIOS (con LOGIN) y su rol
-- ---------------------------------------------------------------------
CREATE USER usr_jefe_taller     WITH PASSWORD 'Jefe_Practica3'     CONNECTION LIMIT 3;
CREATE USER usr_recepcion WITH PASSWORD 'Recepcion_Practica3' CONNECTION LIMIT 5;
CREATE USER usr_mecanico  WITH PASSWORD 'Mecanico_Practica3'  CONNECTION LIMIT 10;
CREATE USER usr_almacen   WITH PASSWORD 'Almacen_Practica3'   CONNECTION LIMIT 3;
CREATE USER usr_auditor   WITH PASSWORD 'Auditor_Practica3'   CONNECTION LIMIT 2
                          VALID UNTIL '2027-12-31';

GRANT rol_jefe_taller TO usr_jefe_taller;
GRANT rol_recepcionista TO usr_recepcion;
GRANT rol_mecanico      TO usr_mecanico;
GRANT rol_almacenero    TO usr_almacen;
GRANT rol_auditor       TO usr_auditor;

-- Ver roles y usuarios creados
SELECT r.rolname AS usuario, r.rolcanlogin AS puede_entrar,
       string_agg(g.rolname, ', ') AS rol
FROM pg_roles r
LEFT JOIN pg_auth_members m ON m.member = r.oid
LEFT JOIN pg_roles g        ON g.oid = m.roleid
WHERE r.rolname IN ('rol_jefe_taller', 'rol_recepcionista', 'rol_mecanico', 'rol_almacenero', 'rol_auditor',
                    'usr_jefe_taller', 'usr_recepcion', 'usr_mecanico', 'usr_almacen', 'usr_auditor')
GROUP BY r.rolname, r.rolcanlogin
ORDER BY r.rolcanlogin, r.rolname;
