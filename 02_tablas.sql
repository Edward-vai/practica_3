

-- 1. CLIENTE: dueños de los vehículos
CREATE TABLE cliente (
    id_cliente   SERIAL       PRIMARY KEY,
    ci           VARCHAR(15)  NOT NULL UNIQUE,
    nombres      VARCHAR(60)  NOT NULL,
    apellidos    VARCHAR(60)  NOT NULL,
    telefono     VARCHAR(15),
    direccion    VARCHAR(120),
    fecha_registro DATE       NOT NULL DEFAULT CURRENT_DATE
);

-- 2. VEHICULO: cada vehículo pertenece a un cliente
CREATE TABLE vehiculo (
    id_vehiculo  SERIAL       PRIMARY KEY,
    placa        VARCHAR(10)  NOT NULL UNIQUE,
    marca        VARCHAR(30)  NOT NULL,
    modelo       VARCHAR(30)  NOT NULL,
    anio         INTEGER      NOT NULL CHECK (anio BETWEEN 1960 AND 2030),
    color        VARCHAR(20),
    id_cliente   INTEGER      NOT NULL REFERENCES cliente(id_cliente)
                              ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 3. MECANICO: personal que realiza los trabajos
CREATE TABLE mecanico (
    id_mecanico  SERIAL       PRIMARY KEY,
    ci           VARCHAR(15)  NOT NULL UNIQUE,
    nombres      VARCHAR(60)  NOT NULL,
    apellidos    VARCHAR(60)  NOT NULL,
    especialidad VARCHAR(40)  NOT NULL,
    telefono     VARCHAR(15),
    activo       BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 4. SERVICIO: catálogo de trabajos (mano de obra)
CREATE TABLE servicio (
    id_servicio  SERIAL        PRIMARY KEY,
    nombre       VARCHAR(60)   NOT NULL UNIQUE,
    descripcion  VARCHAR(150),
    precio       NUMERIC(10,2) NOT NULL CHECK (precio > 0)
);

-- 5. REPUESTO: inventario de repuestos
CREATE TABLE repuesto (
    id_repuesto  SERIAL        PRIMARY KEY,
    codigo       VARCHAR(15)   NOT NULL UNIQUE,
    nombre       VARCHAR(60)   NOT NULL,
    marca        VARCHAR(30),
    precio       NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    stock        INTEGER       NOT NULL DEFAULT 0 CHECK (stock >= 0),
    stock_minimo INTEGER       NOT NULL DEFAULT 5 CHECK (stock_minimo >= 0)
);

-- 6. ORDEN_TRABAJO: ingreso de un vehículo al taller
CREATE TABLE orden_trabajo (
    id_orden      SERIAL        PRIMARY KEY,
    id_vehiculo   INTEGER       NOT NULL REFERENCES vehiculo(id_vehiculo),
    id_mecanico   INTEGER       NOT NULL REFERENCES mecanico(id_mecanico),
    fecha_ingreso DATE          NOT NULL DEFAULT CURRENT_DATE,
    fecha_salida  DATE,
    kilometraje   INTEGER       CHECK (kilometraje >= 0),
    problema      VARCHAR(200)  NOT NULL,
    estado        VARCHAR(15)   NOT NULL DEFAULT 'Pendiente'
                  CHECK (estado IN ('Pendiente', 'En proceso', 'Terminado', 'Entregado')),
    total         NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    CHECK (fecha_salida IS NULL OR fecha_salida >= fecha_ingreso)
);

-- 7. ORDEN_SERVICIO: servicios realizados en cada orden (detalle)
CREATE TABLE orden_servicio (
    id_orden     INTEGER       NOT NULL REFERENCES orden_trabajo(id_orden) ON DELETE CASCADE,
    id_servicio  INTEGER       NOT NULL REFERENCES servicio(id_servicio),
    cantidad     INTEGER       NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    precio       NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    PRIMARY KEY (id_orden, id_servicio)
);

-- 8. ORDEN_REPUESTO: repuestos usados en cada orden (detalle)
CREATE TABLE orden_repuesto (
    id_orden     INTEGER       NOT NULL REFERENCES orden_trabajo(id_orden) ON DELETE CASCADE,
    id_repuesto  INTEGER       NOT NULL REFERENCES repuesto(id_repuesto),
    cantidad     INTEGER       NOT NULL CHECK (cantidad > 0),
    precio       NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    PRIMARY KEY (id_orden, id_repuesto)
);

-- 9. BITACORA: auditoría de cambios (la llenan los triggers)
CREATE TABLE bitacora (
    id_bitacora  SERIAL       PRIMARY KEY,
    tabla        VARCHAR(30)  NOT NULL,
    operacion    VARCHAR(10)  NOT NULL,
    id_registro  INTEGER,
    detalle      TEXT,
    usuario      VARCHAR(60)  NOT NULL DEFAULT CURRENT_USER,
    fecha        TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- Índices para búsquedas frecuentes
CREATE INDEX idx_vehiculo_cliente ON vehiculo(id_cliente);
CREATE INDEX idx_orden_vehiculo   ON orden_trabajo(id_vehiculo);
CREATE INDEX idx_orden_mecanico   ON orden_trabajo(id_mecanico);
