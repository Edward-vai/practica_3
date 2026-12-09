
\pset null '(nulo)'

\echo '=================================================================='
\echo ' PRUEBA 1. TABLAS Y CANTIDAD DE REGISTROS (mínimo 10 por tabla)'
\echo '=================================================================='
SELECT 'cliente' AS tabla, COUNT(*) AS registros FROM cliente
UNION ALL SELECT 'vehiculo',       COUNT(*) FROM vehiculo
UNION ALL SELECT 'mecanico',       COUNT(*) FROM mecanico
UNION ALL SELECT 'servicio',       COUNT(*) FROM servicio
UNION ALL SELECT 'repuesto',       COUNT(*) FROM repuesto
UNION ALL SELECT 'orden_trabajo',  COUNT(*) FROM orden_trabajo
UNION ALL SELECT 'orden_servicio', COUNT(*) FROM orden_servicio
UNION ALL SELECT 'orden_repuesto', COUNT(*) FROM orden_repuesto
UNION ALL SELECT 'bitacora',       COUNT(*) FROM bitacora;

\echo '=================================================================='
\echo ' PRUEBA 2. RESTRICCIONES DE INTEGRIDAD (deben dar ERROR)'
\echo '=================================================================='
\echo '--- 2.1 PRIMARY KEY / UNIQUE: CI de cliente repetido'
INSERT INTO cliente (ci, nombres, apellidos) VALUES ('5012345', 'Otro', 'Cliente');
\echo '--- 2.2 FOREIGN KEY: vehículo de un cliente que no existe'
INSERT INTO vehiculo (placa, marca, modelo, anio, id_cliente) VALUES ('1111-ZZZ', 'Kia', 'Picanto', 2020, 999);
\echo '--- 2.3 CHECK: estado de orden no permitido'
UPDATE orden_trabajo SET estado = 'Perdido' WHERE id_orden = 1;
\echo '--- 2.4 CHECK: precio negativo'
INSERT INTO servicio (nombre, precio) VALUES ('Servicio gratis', -10);
\echo '--- 2.5 ON DELETE RESTRICT: no se puede borrar un cliente que tiene vehículos'
DELETE FROM cliente WHERE id_cliente = 1;

\echo '=================================================================='
\echo ' PRUEBA 3. ROLES Y USUARIOS'
\echo '=================================================================='
SELECT r.rolname AS usuario, g.rolname AS rol, r.rolconnlimit AS max_conexiones
FROM pg_roles r
JOIN pg_auth_members m ON m.member = r.oid
JOIN pg_roles g        ON g.oid = m.roleid
WHERE r.rolname LIKE 'usr_%'
ORDER BY r.rolname;

\echo '=================================================================='
\echo ' PRUEBA 4. PERMISOS (GRANT / REVOKE) probando con cada usuario'
\echo '=================================================================='
\echo '--- 4.1 usr_recepcion PUEDE registrar un cliente'
SET ROLE usr_recepcion;
INSERT INTO cliente (ci, nombres, apellidos, telefono) VALUES ('5112345', 'Daniel', 'Quispe Rocha', '70011011');
\echo '--- 4.1 usr_recepcion NO puede borrar clientes (REVOKE DELETE) -> ERROR esperado'
DELETE FROM cliente WHERE ci = '5112345';
RESET ROLE;

\echo '--- 4.2 usr_mecanico PUEDE cambiar el estado de una orden'
SET ROLE usr_mecanico;
UPDATE orden_trabajo SET estado = 'En proceso' WHERE id_orden = 10;
\echo '--- 4.2 usr_mecanico NO puede cambiar el total (permiso solo por columnas) -> ERROR esperado'
UPDATE orden_trabajo SET total = 1 WHERE id_orden = 10;
RESET ROLE;

\echo '--- 4.3 usr_almacen PUEDE actualizar el stock de un repuesto'
SET ROLE usr_almacen;
UPDATE repuesto SET stock = stock + 2 WHERE codigo = 'REP-006';
\echo '--- 4.3 usr_almacen NO puede borrar repuestos (REVOKE DELETE) -> ERROR esperado'
DELETE FROM repuesto WHERE codigo = 'REP-010';
\echo '--- 4.3 usr_almacen NO puede ver los clientes -> ERROR esperado'
SELECT * FROM cliente LIMIT 1;
RESET ROLE;

\echo '--- 4.4 usr_auditor PUEDE leer la bitácora y el nombre de los clientes'
SET ROLE usr_auditor;
SELECT id_bitacora, tabla, operacion, detalle, usuario FROM bitacora ORDER BY id_bitacora LIMIT 3;
SELECT id_cliente, ci, nombres, apellidos FROM cliente LIMIT 3;
\echo '--- 4.4 usr_auditor NO puede ver el teléfono del cliente (REVOKE + GRANT por columna) -> ERROR esperado'
SELECT nombres, telefono FROM cliente LIMIT 3;
\echo '--- 4.4 usr_auditor NO puede modificar nada -> ERROR esperado'
UPDATE servicio SET precio = 1 WHERE id_servicio = 1;
RESET ROLE;

\echo '--- 4.5 usr_jefe_taller PUEDE hacer todo (crea y borra un servicio de prueba)'
SET ROLE usr_jefe_taller;
INSERT INTO servicio (nombre, precio) VALUES ('Lavado de motor', 90.00);
DELETE FROM servicio WHERE nombre = 'Lavado de motor';
RESET ROLE;

\echo '=================================================================='
\echo ' PRUEBA 5. FUNCIONES ALMACENADAS'
\echo '=================================================================='
\echo '--- F1 fn_total_orden(1): 80 + 120 + 35 = 235.00'
SELECT fn_total_orden(1) AS total_orden_1;
\echo '--- F2 fn_ordenes_mecanico: órdenes del mecánico 1 en 2026'
SELECT fn_ordenes_mecanico(1, '2026-01-01', '2026-12-31') AS ordenes_mecanico_1;
\echo '--- F3 fn_historial_vehiculo: historial de la placa 2345-abc (se normaliza a mayúsculas)'
SELECT * FROM fn_historial_vehiculo('2345-abc');
\echo '--- F4 fn_repuestos_bajo_stock: repuestos para reponer'
SELECT * FROM fn_repuestos_bajo_stock();
\echo '--- F5 fn_ingresos_mes: ingresos de julio y agosto de 2026'
SELECT fn_ingresos_mes(2026, 7) AS julio, fn_ingresos_mes(2026, 8) AS agosto;
\echo '--- F5 con mes no válido -> ERROR esperado'
SELECT fn_ingresos_mes(2026, 13);

\echo '=================================================================='
\echo ' PRUEBA 6. PROCEDIMIENTOS ALMACENADOS'
\echo '=================================================================='
\echo '--- P1 sp_abrir_orden: nueva orden para la placa 3456-BCD'
CALL sp_abrir_orden('3456-bcd', 3, 101500, 'Luces del tablero parpadean', NULL);
\echo '--- P1 con placa inexistente -> ERROR esperado'
CALL sp_abrir_orden('0000-XXX', 3, 1000, 'Prueba', NULL);

\echo '--- P2 sp_agregar_servicio: diagnóstico y revisión eléctrica a la orden nueva (11)'
CALL sp_agregar_servicio(11, 5);
CALL sp_agregar_servicio(11, 6);
SELECT id_orden, estado, total FROM orden_trabajo WHERE id_orden = 11;

\echo '--- P3 sp_agregar_repuesto: 1 batería REP-006 a la orden 11 (stock antes y después)'
SELECT codigo, stock FROM repuesto WHERE codigo = 'REP-006';
CALL sp_agregar_repuesto(11, 'REP-006', 1);
SELECT codigo, stock FROM repuesto WHERE codigo = 'REP-006';
SELECT * FROM orden_repuesto WHERE id_orden = 11;

\echo '--- P4 sp_cerrar_orden: cierra la orden 11 (60 + 70 + 650 = 780.00)'
CALL sp_cerrar_orden(11, NULL);
SELECT id_orden, estado, fecha_salida, total FROM orden_trabajo WHERE id_orden = 11;

\echo '--- P5 sp_reponer_stock: llegan 20 líquidos de frenos REP-009'
SELECT codigo, stock, precio FROM repuesto WHERE codigo = 'REP-009';
CALL sp_reponer_stock('REP-009', 20, 42.00);
SELECT codigo, stock, precio FROM repuesto WHERE codigo = 'REP-009';

\echo '=================================================================='
\echo ' PRUEBA 7. TRIGGERS'
\echo '=================================================================='
\echo '--- T1 trg_normalizar_placa: se escribe " 1357-mnp " y se guarda "1357-MNP"'
INSERT INTO vehiculo (placa, marca, modelo, anio, color, id_cliente)
VALUES (' 1357-mnp ', 'toyota', 'Yaris', 2021, 'Rojo', 2);
SELECT placa, marca, modelo FROM vehiculo WHERE placa = '1357-MNP';
\echo '--- T1 placa con formato incorrecto -> ERROR esperado'
INSERT INTO vehiculo (placa, marca, modelo, anio, id_cliente) VALUES ('ABC-123', 'Kia', 'Rio', 2020, 3);

\echo '--- T2 trg_validar_repuesto: pedir más stock del que hay -> ERROR esperado'
INSERT INTO orden_repuesto (id_orden, id_repuesto, cantidad, precio) VALUES (10, 7, 50, 1);
\echo '--- T2 agregar repuesto a una orden ya Entregada -> ERROR esperado'
INSERT INTO orden_repuesto (id_orden, id_repuesto, cantidad, precio) VALUES (1, 3, 1, 1);
\echo '--- T2 + T3: se envía precio 1.00 pero el trigger pone el de catálogo; baja el stock y sube el total'
SELECT id_orden, total FROM orden_trabajo WHERE id_orden = 10;
SELECT codigo, stock FROM repuesto WHERE id_repuesto = 5;
INSERT INTO orden_repuesto (id_orden, id_repuesto, cantidad, precio) VALUES (10, 5, 2, 1.00);
SELECT * FROM orden_repuesto WHERE id_orden = 10;
SELECT codigo, stock FROM repuesto WHERE id_repuesto = 5;
SELECT id_orden, total FROM orden_trabajo WHERE id_orden = 10;
\echo '--- T3 al borrar el repuesto de la orden, el stock vuelve y el total baja'
DELETE FROM orden_repuesto WHERE id_orden = 10 AND id_repuesto = 5;
SELECT codigo, stock FROM repuesto WHERE id_repuesto = 5;
SELECT id_orden, total FROM orden_trabajo WHERE id_orden = 10;

\echo '--- T4 trg_total_servicio: agregar un alineado (120) a la orden 10 actualiza el total'
INSERT INTO orden_servicio (id_orden, id_servicio, cantidad, precio) VALUES (10, 4, 1, 120.00);
SELECT id_orden, total FROM orden_trabajo WHERE id_orden = 10;

\echo '--- T5 trg_auditoria_repuesto: cambio de precio queda en la bitácora'
UPDATE repuesto SET precio = 130.00 WHERE codigo = 'REP-001';
SELECT id_bitacora, tabla, operacion, id_registro, detalle, usuario
FROM bitacora
WHERE tabla = 'repuesto' AND id_bitacora > 10
ORDER BY id_bitacora;

\echo '=================================================================='
\echo ' FIN DE LAS PRUEBAS'
\echo '=================================================================='
