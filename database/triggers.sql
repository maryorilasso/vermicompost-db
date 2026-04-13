-- Función para detectar lecturas duplicadas
CREATE OR REPLACE FUNCTION fn_detectar_duplicado()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM lectura
        WHERE nodo_id = NEW.nodo_id
        AND tipo_variable_id = NEW.tipo_variable_id
        AND fecha_medicion = NEW.fecha_medicion
    ) THEN
        INSERT INTO lectura_invalida (
            nodo_id,
            tipo_variable_id,
            valor_recibido,
            fecha_medicion,
            fecha_recepcion,
            tipo_error
        ) VALUES (
            NEW.nodo_id,
            NEW.tipo_variable_id,
            CAST(NEW.valor AS VARCHAR),
            CAST(NEW.fecha_medicion AS VARCHAR),
            NOW(),
            'DUPLICADO'
        );
        RETURN NULL;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger asociado a la tabla lectura
CREATE TRIGGER trg_detectar_duplicado
BEFORE INSERT ON lectura
FOR EACH ROW
EXECUTE FUNCTION fn_detectar_duplicado();