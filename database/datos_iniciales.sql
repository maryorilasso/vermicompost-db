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