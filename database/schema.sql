-- Tabla de camas de vermicompostaje
CREATE TABLE cama_vermicompostaje (
    cama_id    SERIAL PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    ubicacion  VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    latitud    NUMERIC(9,6),
    longitud   NUMERIC(9,6)
);

-- Tabla de nodos sensores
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

-- Tabla de tipos de variable
CREATE TABLE tipo_variable (
    tipo_variable_id SERIAL PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL UNIQUE,
    unidad_medida    VARCHAR(20)  NOT NULL
);

-- Tabla de lecturas válidas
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

-- Tabla de lecturas inválidas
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

-- Tabla de auditoría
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