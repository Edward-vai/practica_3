
DROP DATABASE IF EXISTS taller_mecanico_db;

CREATE DATABASE taller_mecanico_db
    WITH ENCODING = 'UTF8'
    TEMPLATE = template0;

COMMENT ON DATABASE taller_mecanico_db IS
    'Práctica 3: base de datos de un taller mecánico (clientes, vehículos, órdenes de trabajo)';
