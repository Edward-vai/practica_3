
INSERT INTO cliente (ci, nombres, apellidos, telefono, direccion, fecha_registro) VALUES
('5012345', 'Juan Carlos', 'Mamani Flores',   '70011001', 'Av. Villazón 120',        '2026-01-10'),
('5023456', 'María Elena', 'Choque Vargas',   '70011002', 'Calle Linares 45',        '2026-01-15'),
('5034567', 'Pedro',       'Condori Quispe',  '70011003', 'Av. Las Banderas 300',    '2026-02-02'),
('5045678', 'Ana Lucía',   'Rojas Huanca',    '70011004', 'Calle Bolívar 78',        '2026-02-20'),
('5056789', 'Luis Alberto','Gutiérrez Paz',   '70011005', 'Av. Cívica 15',           '2026-03-05'),
('5067890', 'Rosa',        'Apaza Limachi',   '70011006', 'Calle Chuquisaca 210',    '2026-03-18'),
('5078901', 'Jorge',       'Fernández Copa',  '70011007', 'Av. Pedro Domingo Murillo 9', '2026-04-01'),
('5089012', 'Carmen',      'Torrez Nina',     '70011008', 'Calle Oruro 56',          '2026-04-22'),
('5090123', 'Ricardo',     'Vela Mendoza',    '70011009', 'Av. Sevilla 400',         '2026-05-10'),
('5101234', 'Sofía',       'Ayala Cruz',      '70011010', 'Calle Cobija 33',         '2026-05-28');

INSERT INTO vehiculo (placa, marca, modelo, anio, color, id_cliente) VALUES
('2345-ABC', 'Toyota',     'Corolla',  2012, 'Blanco', 1),
('3456-BCD', 'Nissan',     'Sentra',   2015, 'Gris',   2),
('4567-CDE', 'Suzuki',     'Swift',    2018, 'Rojo',   3),
('1234-DEF', 'Toyota',     'Hilux',    2010, 'Plomo',  4),
('5678-EFG', 'Hyundai',    'Accent',   2016, 'Azul',   5),
('6789-FGH', 'Volkswagen', 'Gol',      2014, 'Negro',  6),
('7890-GHI', 'Kia',        'Rio',      2019, 'Blanco', 7),
('8901-HIJ', 'Toyota',     'Probox',   2008, 'Blanco', 8),
('9012-IJK', 'Mitsubishi', 'L200',     2011, 'Verde',  9),
('2468-JKL', 'Honda',      'Civic',    2013, 'Plata',  1);

INSERT INTO mecanico (ci, nombres, apellidos, especialidad, telefono, activo) VALUES
('6011111', 'Carlos',   'Quispe Mamani',  'Motor',          '71122001', TRUE),
('6022222', 'Marco',    'Huarachi Choque','Frenos',         '71122002', TRUE),
('6033333', 'Víctor',   'Cruz Ramos',     'Electricidad',   '71122003', TRUE),
('6044444', 'Ramiro',   'Poma Condori',   'Suspensión',     '71122004', TRUE),
('6055555', 'Edwin',    'Nina Flores',    'Motor',          '71122005', TRUE),
('6066666', 'Fabián',   'Copa Rojas',     'Caja de cambios','71122006', TRUE),
('6077777', 'Hugo',     'Limachi Paz',    'Inyección',      '71122007', TRUE),
('6088888', 'Wilson',   'Torrez Apaza',   'Chapería',       '71122008', TRUE),
('6099999', 'Germán',   'Vargas Ayala',   'Pintura',        '71122009', TRUE),
('6100000', 'Rubén',    'Mendoza Vela',   'Diagnóstico',    '71122010', FALSE);

INSERT INTO servicio (nombre, descripcion, precio) VALUES
('Cambio de aceite',        'Cambio de aceite de motor y revisión de niveles', 80.00),
('Afinado de motor',        'Cambio de bujías, limpieza y calibración',       250.00),
('Cambio de pastillas',     'Cambio de pastillas de freno (un eje)',          100.00),
('Alineado y balanceado',   'Alineación de dirección y balanceo de 4 ruedas', 120.00),
('Diagnóstico por escáner', 'Lectura de fallas con escáner',                   60.00),
('Revisión eléctrica',      'Revisión de batería, alternador y luces',          70.00),
('Cambio de embrague',      'Cambio de kit de embrague',                       450.00),
('Limpieza de inyectores',  'Limpieza por ultrasonido',                        180.00),
('Cambio de amortiguadores','Cambio de amortiguadores (par)',                  200.00),
('Pintura de pieza',        'Pintado de una pieza de carrocería',              300.00);

INSERT INTO repuesto (codigo, nombre, marca, precio, stock, stock_minimo) VALUES
('REP-001', 'Aceite 20W50 (galón)',      'Castrol',  120.00, 25, 5),
('REP-002', 'Filtro de aceite',          'Bosch',     35.00, 30, 8),
('REP-003', 'Bujía',                     'NGK',       25.00, 40, 10),
('REP-004', 'Pastillas de freno',        'Brembo',   150.00, 12, 4),
('REP-005', 'Filtro de aire',            'Mann',      45.00, 18, 5),
('REP-006', 'Batería 12V 60Ah',          'Varta',    650.00,  4, 2),
('REP-007', 'Kit de embrague',           'Luk',      900.00,  3, 2),
('REP-008', 'Amortiguador delantero',    'Monroe',   380.00,  6, 4),
('REP-009', 'Líquido de frenos DOT4',    'Bosch',     40.00,  3, 5),
('REP-010', 'Correa de distribución',    'Gates',    220.00,  7, 3);

INSERT INTO orden_trabajo (id_vehiculo, id_mecanico, fecha_ingreso, fecha_salida, kilometraje, problema, estado, total) VALUES
( 1, 1, '2026-06-02', '2026-06-02', 185000, 'Mantenimiento de rutina',          'Entregado', 235.00),
( 2, 2, '2026-06-10', '2026-06-11',  98000, 'Ruido al frenar',                  'Entregado', 250.00),
( 3, 3, '2026-07-05', '2026-07-05',  45000, 'No enciende en las mañanas',       'Entregado', 720.00),
( 4, 4, '2026-07-20', '2026-07-22', 230000, 'Golpe en la suspensión',           'Entregado', 960.00),
( 5, 5, '2026-08-03', '2026-08-04',  76000, 'Pérdida de fuerza en subidas',     'Entregado', 395.00),
( 6, 6, '2026-08-25', '2026-08-28', 150000, 'El embrague patina',               'Entregado',1350.00),
( 7, 7, '2026-09-14', '2026-09-15',  32000, 'Consume mucho combustible',        'Terminado', 240.00),
( 8, 1, '2026-10-06', NULL,         260000, 'Cambio de aceite y filtros',       'En proceso',200.00),
( 9, 2, '2026-11-12', NULL,         140000, 'Pedal de freno esponjoso',         'En proceso',140.00),
(10, 5, '2026-12-01', NULL,          88000, 'Revisión general antes de viaje',  'Pendiente',   0.00);

INSERT INTO orden_servicio (id_orden, id_servicio, cantidad, precio) VALUES
(1, 1, 1,  80.00),
(2, 3, 1, 100.00),
(3, 6, 1,  70.00),
(4, 9, 1, 200.00),
(5, 2, 1, 250.00),
(6, 7, 1, 450.00),
(7, 8, 1, 180.00),
(7, 5, 1,  60.00),
(8, 1, 1,  80.00),
(9, 3, 1, 100.00);

INSERT INTO orden_repuesto (id_orden, id_repuesto, cantidad, precio) VALUES
(1, 1, 1, 120.00),
(1, 2, 1,  35.00),
(2, 4, 1, 150.00),
(3, 6, 1, 650.00),
(4, 8, 2, 380.00),
(5, 3, 4,  25.00),
(5, 5, 1,  45.00),
(6, 7, 1, 900.00),
(8, 1, 1, 120.00),
(9, 9, 1,  40.00);

-- Registros iniciales de la bitácora (los siguientes los generan los triggers)
INSERT INTO bitacora (tabla, operacion, id_registro, detalle, usuario, fecha) VALUES
('cliente',       'INSERT', 1, 'Carga inicial de clientes',      'postgres', '2026-06-01 08:00'),
('vehiculo',      'INSERT', 1, 'Carga inicial de vehículos',     'postgres', '2026-06-01 08:05'),
('mecanico',      'INSERT', 1, 'Carga inicial de mecánicos',     'postgres', '2026-06-01 08:10'),
('servicio',      'INSERT', 1, 'Carga inicial de servicios',     'postgres', '2026-06-01 08:15'),
('repuesto',      'INSERT', 1, 'Carga inicial de repuestos',     'postgres', '2026-06-01 08:20'),
('orden_trabajo', 'INSERT', 1, 'Carga inicial de órdenes',       'postgres', '2026-06-01 08:25'),
('orden_servicio','INSERT', 1, 'Carga inicial de servicios por orden', 'postgres', '2026-06-01 08:30'),
('orden_repuesto','INSERT', 1, 'Carga inicial de repuestos por orden', 'postgres', '2026-06-01 08:35'),
('repuesto',      'UPDATE', 9, 'Ajuste de inventario de líquido de frenos', 'postgres', '2026-06-01 08:40'),
('mecanico',      'UPDATE',10, 'Mecánico Rubén Mendoza dado de baja',       'postgres', '2026-06-01 08:45');
