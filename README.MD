# VERMICOMPOST-DB

## Base de datos para el sistema de monitoreo inteligente de vermicompostaje

Este repositorio contiene el diseño e implementación del componente de base de datos 
del proyecto "Diseño de una arquitectura Edge-AIoT con gemelos digitales para el 
control de procesos de vermicompostaje: enfoque en gestión de datos y estructura del 
sistema", desarrollado como trabajo de grado en el programa de Ingeniería Informática 
de la Universidad Autónoma de Occidente.

---

## Contexto del proyecto

El vermicompostaje es un proceso biotecnológico sostenible que transforma residuos 
orgánicos en abono de alta calidad mediante la acción de lombrices y microorganismos. 
Su implementación a escala requiere el monitoreo continuo de variables críticas como 
la temperatura, la humedad relativa y el pH, cuyas variaciones afectan directamente 
la salud de las lombrices, la actividad microbiana y la calidad del humus producido.

El proyecto integra una infraestructura IoT ya existente, compuesta por nodos sensores 
basados en Raspberry Pi Pico W, una red Zigbee y un gateway Raspberry Pi 4, bajo una 
arquitectura Edge-AIoT. Esta infraestructura captura mediciones cada 10 segundos y las 
envía de forma consolidada cada 30 minutos hacia el sistema de almacenamiento.

El sistema se compone de tres componentes principales desarrollados en paralelo:
- **Base de datos**: diseño, implementación y gestión del almacenamiento estructurado
- **Backend**: recepción, validación y persistencia de la telemetría IoT
- **Visualización**: dashboards analíticos en Grafana para el monitoreo del proceso

---

## Rol y alcance de este componente

Este repositorio corresponde al componente de **base de datos**, cuyo desarrollo estuvo 
a cargo de **Maryori Alejandra Lasso Díaz**, estudiante de Ingeniería Informática de 
la Universidad Autónoma de Occidente.

El alcance de este componente incluye:

- Análisis de los requisitos funcionales y no funcionales del sistema definidos en el SRS
- Diseño del modelo conceptual, lógico y físico de la base de datos
- Implementación del esquema en PostgreSQL desplegado en Railway
- Definición de restricciones de integridad referencial, índices y vistas
- Implementación de triggers para el manejo automático de lecturas duplicadas
- Separación estructural entre lecturas válidas e inválidas para garantizar trazabilidad
- Validación del modelo mediante pruebas de integridad, persistencia y consulta histórica

---

## Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| PostgreSQL | Motor de base de datos relacional |
| Railway | Plataforma de despliegue en la nube |
| DBeaver | Cliente de administración y gestión de la BD |

---

## Estructura del repositorio
VERMICOMPOST-DB/
│
├── README.md
│
├── sql/
│   ├── schema.sql          # Creación de tablas, índices y restricciones
│   ├── datos_iniciales.sql # Datos de prueba y configuración inicial
│   └── triggers.sql        # Función y trigger de detección de duplicados
│
├── documentation/
│   └── DER.png                # Diagrama Entidad-Relación del sistema
│
└── docker-compose.yml         # Configuración para entorno local

---

## Modelo de datos

El esquema de la base de datos está compuesto por las siguientes tablas principales:

- **cama_vermicompostaje**: registra las camas del proceso con su ubicación geográfica
- **nodo_sensor**: almacena los nodos sensores asociados a cada cama
- **tipo_variable**: catálogo de variables monitoreadas (temperatura, humedad, pH)
- **lectura**: almacena las telemetrías válidas recibidas desde la infraestructura IoT
- **lectura_invalida**: almacena las telemetrías rechazadas con su motivo de invalidación
- **auditoria**: registra las operaciones realizadas sobre el sistema
- **v_lecturas_recientes**: vista que expone las lecturas de las últimas 24 horas

---

## Instrucciones de uso

Para reproducir el esquema en un entorno local, ejecuta los scripts en el siguiente orden:

```sql
-- 1. Crear las tablas y estructuras
\i sql/schema.sql

-- 2. Insertar los datos iniciales
\i sql/datos_iniciales.sql

-- 3. Crear los triggers
\i sql/triggers.sql
```

---

## Autor

**Maryori Alejandra Lasso Díaz**  
Estudiante de Ingeniería Informática  
Universidad Autónoma de Occidente  
maryori.lasso@uao.edu.co  

Director académico: **Juan Manuel Nuñez Velasco**  
jmnunez@uao.edu.co
