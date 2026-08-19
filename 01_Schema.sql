-- =============================================================================
-- PROYECTO: Base de Datos Actuarial para Seguros de Autos (AutoRisk DB)
-- SCRIPT 01: Creación del Esquema Relacional, Tablas y Restricciones (DDL)
-- =============================================================================


            -- -----------------------------------------------------------------------------
            -- 1. BASE DE DATOS: actuarial
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN:
            -- Crea el espacio de trabajo (esquema) donde residirán todas las tablas.
            -- 'IF NOT EXISTS' evita que el script arroje un error si la base ya fue creada.
            -- 'USE' activa la base de datos para que las siguientes tablas se creen dentro.
            -- -----------------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS actuarial;
USE actuarial;

            -- -----------------------------------------------------------------------------
            -- 2. TABLA: users (Tomadores / Asegurados)
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN DEL MODELO:
            -- Almacena a las personas físicas que contratan las pólizas.
            --
            -- DECISIONES DE DISEÑO Y TIPOS DE DATOS:
            -- - id_users: Clave primaria autoincremental para indexar rápidamente a cada cliente.
            -- - fechanacimiento (DATE): Variable crítica para calcular la edad del conductor y 
            --   segmentar por tramos de riesgo actuarial.
            -- - dni (CHAR(9)): Longitud fija de 9 caracteres (8 números + 1 letra). 'UNIQUE' 
            --   evita duplicar clientes por error.
            -- - antiguedadcarnet (INT): Años de experiencia conduciendo; clave para el recargo novel.
            -- - codigopostal (VARCHAR(5)): Permite tarifar según el riesgo geográfico de la zona.
            --
            -- RESTRICCIONES (CONSTRAINTS):
            -- - check_antiguedad: La experiencia no puede ser negativa (un novel tiene 0 años).
            -- - check_dni: Obliga a que el campo contenga estrictamente 9 caracteres.
            -- -----------------------------------------------------------------------------

CREATE TABLE users (
    id_users INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    apellido VARCHAR(40) NOT NULL,
    fechanacimiento DATE NOT NULL,
    dni CHAR(9) UNIQUE NOT NULL,
    antiguedadcarnet INT NOT NULL,
    codigopostal VARCHAR(5) NOT NULL,
    CONSTRAINT check_antiguedad CHECK (antiguedadcarnet >= 0),
    CONSTRAINT check_dni CHECK (CHAR_LENGTH(dni) = 9)
);


            -- -----------------------------------------------------------------------------
            -- 3. TABLA: polizas (Contratos de Seguro de Autos)
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN DEL MODELO:
            -- Representa los contratos de suscripción. Tiene una relación 1:N con 'users'
            -- (un mismo tomador puede tener asegurados varios vehículos a la vez).
            --
            -- DECISIONES DE DISEÑO Y TIPOS DE DATOS:
            -- - numeropoliza: Código comercial identificador del contrato, único por póliza.
            -- - id_users: Clave foránea que enlaza el contrato con el cliente titular.
            -- - prima (DECIMAL(10,2)): Importe exacto de la prima emitida sin errores de redondeo.
            -- - bonus_malus (DECIMAL(4,2)): Multiplicador según el historial de siniestros.
            --   Empieza en 1.00 (tarifa estándar / 100%), baja con bonus y sube con penalizaciones.
            --
            -- RESTRICCIONES (CONSTRAINTS):
            --   - fk_polizas_users: Clave foránea que vincula la póliza con el tomador ('users').
            --     * ¿Qué hace 'ON DELETE CASCADE'?
            --       Garantiza la integridad referencial automatizando la limpieza de datos:
            --       Si un asegurado es eliminado de la tabla 'users' (por ejemplo, por baja definitiva
            --       o derecho de supresión RGPD), la base de datos eliminará en cadena ('en cascada')
            --       todas las pólizas contratadas a su nombre sin intervención manual.
            --     * ¿Por qué es fundamental?
            --       Evita que queden "registros huérfanos" (pólizas asociadas a un 'id_users' inexistente),
            --       lo cual corrompería el modelo y provocaría errores graves en los cruces (JOINs) y
            --       en los reportes analíticos de la cartera.
            -- - check_prima: La prima siempre debe ser un importe positivo mayor a cero.
            -- - check_bonus_malus: Acota el coeficiente comercial entre 0.50 (50%) y 2.50 (250%).
            -- - check_fechas: La fecha de vencimiento debe ser posterior a la fecha de efecto.
            -- -----------------------------------------------------------------------------

CREATE TABLE polizas (
    id_poliza INT AUTO_INCREMENT PRIMARY KEY,
    numeropoliza VARCHAR(20) NOT NULL UNIQUE,
    id_users INT NOT NULL,
    matricula VARCHAR(10) NOT NULL,
    fechainicio DATE NOT NULL,
    fechafin DATE NOT NULL,
    prima DECIMAL(10,2) NOT NULL,
    bonus_malus DECIMAL(4,2) NOT NULL DEFAULT 1.00,
    CONSTRAINT fk_polizas_users FOREIGN KEY (id_users)
        REFERENCES users(id_users)
        ON DELETE CASCADE,
    CONSTRAINT check_prima CHECK (prima > 0),
    CONSTRAINT check_bonus_malus CHECK (bonus_malus >= 0.50 AND bonus_malus <= 2.50),
    CONSTRAINT check_fechas CHECK (fechafin > fechainicio)
);


            -- -----------------------------------------------------------------------------
            -- 4. TABLA: coberturas (Catálogo de Garantías)
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN DEL MODELO:
            -- Es la tabla maestra de garantías disponibles que la aseguradora ofrece 
            -- (Responsabilidad Civil, Lunas, Robo, Incendio, Todo Riesgo, etc.).
            --
            -- DECISIONES DE DISEÑO Y TIPOS DE DATOS:
            -- - codigo (VARCHAR(50)): Código técnico corto y único para consultas y tarificación.
            -- - nombre: Descripción comercial completa de la cobertura.
            -- - limite_indemnizacion: Capital máximo garantizado que asume la entidad.
            --
            -- RESTRICCIONES (CONSTRAINTS):
            -- - check_indemnizacion: El límite contratado debe ser un importe mayor a cero.
            -- -----------------------------------------------------------------------------

CREATE TABLE coberturas (
    id_cobertura INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    limite_indemnizacion DECIMAL(10,2) NOT NULL,
    CONSTRAINT check_indemnizacion CHECK (limite_indemnizacion > 0)
);


            -- -----------------------------------------------------------------------------
            -- 5. TABLA: coberturas_polizas (Asignación Póliza - Coberturas)
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN DEL MODELO:
            -- Tabla puente que resuelve la relación muchos a muchos (N:M). Una póliza puede
            -- contratar varias garantías y una garantía está presente en muchas pólizas.
            --
            -- DECISIONES DE DISEÑO Y TIPOS DE DATOS:
            -- - PRIMARY KEY (id_poliza, id_cobertura): Clave primaria compuesta por ambos IDs.
            --   Evita duplicidades (impide añadir dos veces la misma garantía al mismo contrato).
            --
            -- RESTRICCIONES (CONSTRAINTS):
            -- - fk_pc_polizas: Conecta con 'polizas'. 'ON DELETE CASCADE' elimina las asignaciones
            --   si se anula la póliza.
            -- - fk_pc_cobertura: Conecta con la tabla maestra de 'coberturas'. Es fk de foreign key y pc de polizas-coberturas
            -- -----------------------------------------------------------------------------

CREATE TABLE coberturas_polizas (
    id_poliza INT NOT NULL,
    id_cobertura INT NOT NULL,
    PRIMARY KEY (id_poliza, id_cobertura),
    CONSTRAINT fk_pc_polizas FOREIGN KEY (id_poliza)
        REFERENCES polizas(id_poliza)
        ON DELETE CASCADE,
    CONSTRAINT fk_pc_cobertura FOREIGN KEY (id_cobertura)
        REFERENCES coberturas(id_cobertura)
);


            -- -----------------------------------------------------------------------------
            -- 6. TABLA: siniestros (Registro de Accidentes y Provisiones)
            -- -----------------------------------------------------------------------------
            -- EXPLICACIÓN DEL MODELO:
            -- Registra los eventos cubiertos ocurridos durante la vigencia de los contratos.
            -- Relación 1:N con 'polizas' (un contrato puede acumular varios siniestros al año).
            --
            -- DECISIONES DE DISEÑO Y TIPOS DE DATOS:
            -- - id_poliza: Clave foránea que identifica el contrato donde impacta el gasto.
            -- - fecha_siniestro (DATE): Fecha del evento; clave para estudiar la siniestralidad del periodo.
            -- - importe_pagado: Dinero liquidado y desembolsado efectivamente por la aseguradora.
            -- - reserva_pendiente: Provisión técnica estimada que aún queda por pagar para cerrar el caso.
            -- - estado: Estado administrativo del expediente ('ABIERTO', 'CERRADO' o 'RECHAZADO').
            --
            -- RESTRICCIONES (CONSTRAINTS):
            -- - fk_siniestros_poliza: Conecta con 'polizas'. Borra siniestros en cascada si se borra el contrato.
            -- - check_estado: Restringe los valores permitidos únicamente a los tres estados válidos.
            -- - check_importes: Garantiza que los pagos y provisiones no sean negativos.
            -- -----------------------------------------------------------------------------

CREATE TABLE siniestros (
    id_siniestro INT AUTO_INCREMENT PRIMARY KEY,
    id_poliza INT NOT NULL,
    fecha_siniestro DATE NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    importe_pagado DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    reserva_pendiente DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    estado VARCHAR(15) NOT NULL DEFAULT 'ABIERTO',
    CONSTRAINT fk_siniestros_poliza FOREIGN KEY (id_poliza)
        REFERENCES polizas(id_poliza)
        ON DELETE CASCADE,
    CONSTRAINT check_estado CHECK (estado IN ('ABIERTO', 'CERRADO', 'RECHAZADO')),
    CONSTRAINT check_importes CHECK (importe_pagado >= 0 AND reserva_pendiente >= 0)
);
