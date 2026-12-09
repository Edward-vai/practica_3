

| Requisito de la práctica | Qué se implementó |
|---|---|
| Mínimo 6 tablas relacionadas | 9 tablas: `cliente`, `vehiculo`, `mecanico`, `servicio`, `repuesto`, `orden_trabajo`, `orden_servicio`, `orden_repuesto`, `bitacora` |
| Claves y restricciones | `PRIMARY KEY`, `FOREIGN KEY` (con `ON DELETE RESTRICT/CASCADE`), `UNIQUE`, `NOT NULL`, `CHECK`, `DEFAULT` |
| 10 registros por tabla | `03_insercion_datos.sql` (datos ficticios) |
| 5 roles | `rol_jefe_taller`, `rol_recepcionista`, `rol_mecanico`, `rol_almacenero`, `rol_auditor` |
| 5 usuarios | `usr_jefe_taller`, `usr_recepcion`, `usr_mecanico`, `usr_almacen`, `usr_auditor` |
| 5 configuraciones GRANT/REVOKE | Acceso total, sin borrar clientes, permiso por columnas, sin borrar repuestos, solo lectura sin datos personales |
| 5 funciones | `fn_total_orden`, `fn_ordenes_mecanico`, `fn_historial_vehiculo`, `fn_repuestos_bajo_stock`, `fn_ingresos_mes` |
| 5 procedimientos | `sp_abrir_orden`, `sp_agregar_servicio`, `sp_agregar_repuesto`, `sp_cerrar_orden`, `sp_reponer_stock` |
| 5 triggers | `trg_normalizar_placa`, `trg_validar_repuesto`, `trg_descontar_stock`, `trg_total_servicio`, `trg_auditoria_repuesto` |



### Roles y permisos

| Rol | Usuario | Permisos |
|---|---|---|
| `rol_jefe_taller` | `usr_jefe_taller` | Todos los privilegios sobre todas las tablas |
| `rol_recepcionista` | `usr_recepcion` | Registra clientes, vehículos y órdenes. `REVOKE DELETE` en clientes |
| `rol_mecanico` | `usr_mecanico` | Agrega servicios/repuestos; en `orden_trabajo` solo puede cambiar `estado` y `fecha_salida` |
| `rol_almacenero` | `usr_almacen` | Maneja `repuesto`. `REVOKE DELETE` en repuestos |
| `rol_auditor` | `usr_auditor` | Solo lectura; en `cliente` no ve teléfono ni dirección |

> Las contraseñas de los usuarios en `04_roles_usuarios.sql` son 

### Triggers

| Trigger | Tabla | Momento | Qué hace |
|---|---|---|---|
| `trg_normalizar_placa` | vehiculo | BEFORE INSERT/UPDATE | Pasa la placa a mayúsculas y rechaza formatos inválidos |
| `trg_validar_repuesto` | orden_repuesto | BEFORE INSERT | Verifica stock y estado de la orden; pone el precio del catálogo |
| `trg_descontar_stock` | orden_repuesto | AFTER INSERT/DELETE | Descuenta o devuelve el stock y actualiza el total de la orden |
| `trg_total_servicio` | orden_servicio | AFTER INSERT/UPDATE/DELETE | Recalcula el total de la orden |
| `trg_auditoria_repuesto` | repuesto | AFTER INSERT/UPDATE/DELETE | Guarda en `bitacora` quién cambió precio o stock |



