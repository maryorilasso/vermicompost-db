-- ============================================================
-- CREACIÓN DE TABLAS
-- ============================================================

CREATE TABLE cama_vermicompostaje (
    cama_id    SERIAL PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    ubicacion  VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    latitud    NUMERIC(9,6),
    longitud   NUMERIC(9,6)
);

CREATE TABLE nodo_sensor (
    nodo_id                 SERIAL PRIMARY KEY,
    cama_id                 INT NOT NULL,
    codigo_nodo             VARCHAR(50) UNIQUE NOT NULL,
    created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ultima_lectura_recibida TIMESTAMP,

    CONSTRAINT fk_nodo_cama FOREIGN KEY (cama_id)
        REFERENCES cama_vermicompostaje(cama_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE INDEX idx_nodo_cama ON nodo_sensor(cama_id);

CREATE TABLE tipo_variable (
    tipo_variable_id SERIAL PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL UNIQUE,
    unidad_medida    VARCHAR(20)  NOT NULL
);

CREATE TABLE lectura (
    lectura_id       BIGSERIAL PRIMARY KEY,
    nodo_id          INT NOT NULL,
    tipo_variable_id INT NOT NULL,
    valor            NUMERIC(10,2) NOT NULL,
    fecha_medicion   TIMESTAMP NOT NULL,
    fecha_recepcion  TIMESTAMP,

    CONSTRAINT fk_lectura_nodo FOREIGN KEY (nodo_id)
        REFERENCES nodo_sensor(nodo_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_lectura_tipo_variable FOREIGN KEY (tipo_variable_id)
        REFERENCES tipo_variable(tipo_variable_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE INDEX idx_lectura_nodo_fecha ON lectura(nodo_id, fecha_medicion);
CREATE INDEX idx_lectura_tipo_fecha ON lectura(tipo_variable_id, fecha_medicion);

CREATE TABLE lectura_invalida (
    lectura_invalida_id BIGSERIAL PRIMARY KEY,
    nodo_id             INT,
    tipo_variable_id    INT,
    valor_recibido      VARCHAR(100),
    fecha_medicion      VARCHAR(100),
    fecha_recepcion     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_error          VARCHAR(50),

    CONSTRAINT fk_linvalida_nodo FOREIGN KEY (nodo_id)
        REFERENCES nodo_sensor(nodo_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT fk_linvalida_tipo_variable FOREIGN KEY (tipo_variable_id)
        REFERENCES tipo_variable(tipo_variable_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE INDEX idx_linvalida_nodo ON lectura_invalida(nodo_id);
CREATE INDEX idx_linvalida_tipo_error ON lectura_invalida(tipo_error);

CREATE TABLE auditoria (
    auditoria_id   BIGSERIAL PRIMARY KEY,
    usuario        VARCHAR(100) NOT NULL,
    accion         VARCHAR(20)  NOT NULL,
    tabla_afectada VARCHAR(100) NOT NULL,
    fecha_hora     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    detalle        TEXT
);

-- ============================================================
-- VISTA
-- ============================================================

CREATE VIEW v_lecturas_recientes AS
SELECT
    l.lectura_id,
    n.codigo_nodo,
    c.nombre AS cama,
    tv.nombre AS variable,
    tv.unidad_medida,
    l.valor,
    l.fecha_medicion
FROM lectura l
JOIN nodo_sensor n ON l.nodo_id = n.nodo_id
JOIN cama_vermicompostaje c ON n.cama_id = c.cama_id
JOIN tipo_variable tv ON l.tipo_variable_id = tv.tipo_variable_id
WHERE l.fecha_medicion >= NOW() - INTERVAL '24 hours'
ORDER BY l.fecha_medicion DESC;

-- ============================================================
-- DATOS INICIALES
-- ============================================================

INSERT INTO tipo_variable (nombre, unidad_medida) VALUES
('Temperatura', '°C'),
('Humedad', '%'),
('pH', 'pH');

INSERT INTO cama_vermicompostaje (nombre, ubicacion, latitud, longitud) VALUES
('Cama A', 'Sector Norte - Invernadero 1',  3.451500, -76.531500),
('Cama B', 'Sector Norte - Invernadero 1',  3.451400, -76.531600),
('Cama C', 'Sector Sur - Exterior',         3.450800, -76.532300);

INSERT INTO nodo_sensor (cama_id, codigo_nodo, created_at) VALUES
(1, 'NODO-001', '2024-01-15 00:00:00'),
(2, 'NODO-002', '2024-01-15 00:00:00'),
(3, 'NODO-003', '2024-02-01 00:00:00');

INSERT INTO lectura (nodo_id, tipo_variable_id, valor, fecha_medicion, fecha_recepcion) VALUES
(1, 1, 22.50, '2024-04-01 06:00:00', '2024-04-01 06:00:05'),
(1, 2, 68.30, '2024-04-01 06:00:00', '2024-04-01 06:00:05'),
(1, 3,  6.80, '2024-04-01 06:00:00', '2024-04-01 06:00:06'),
(2, 1, 24.10, '2024-04-01 06:05:00', '2024-04-01 06:05:04'),
(2, 2, 71.00, '2024-04-01 06:05:00', '2024-04-01 06:05:04'),
(2, 3,  7.10, '2024-04-01 06:05:00', '2024-04-01 06:05:05'),
(3, 1, 19.80, '2024-04-01 06:10:00', '2024-04-01 06:10:03'),
(3, 2, 55.60, '2024-04-01 06:10:00', '2024-04-01 06:10:03'),
(3, 3,  6.50, '2024-04-01 06:10:00', '2024-04-01 06:10:04');

INSERT INTO lectura_invalida
(nodo_id, tipo_variable_id, valor_recibido, fecha_medicion, fecha_recepcion, tipo_error) VALUES
(1,    1,    '150.00', '2024-04-01 08:00:00', '2024-04-01 08:00:01', 'VALOR_IMPOSIBLE'),
(2,    3,    'abc',    '2024-04-01 08:05:00', '2024-04-01 08:05:02', 'FORMATO_INVALIDO'),
(3,    2,    '45.00',  '2099-01-03 00:00:00', '2024-04-01 08:10:00', 'FECHA_FUERA_RANGO'),
(NULL, NULL, NULL,     NULL,                  '2024-04-01 08:15:01', 'NODO_DESCONOCIDO');

UPDATE nodo_sensor SET ultima_lectura_recibida = '2024-04-01 06:00:06' WHERE codigo_nodo = 'NODO-001';
UPDATE nodo_sensor SET ultima_lectura_recibida = '2024-04-01 06:05:05' WHERE codigo_nodo = 'NODO-002';
UPDATE nodo_sensor SET ultima_lectura_recibida = '2024-04-01 06:10:04' WHERE codigo_nodo = 'NODO-003';