-- =============================================================================
-- PROYECTO: Base de Datos Actuarial para Seguros de Autos
-- SCRIPT 01: Creación del esquema y tabla de Tomadores (Asegurados)
-- =============================================================================

-- 1. Creación e inicialización de la base de datos
CREATE DATABASE IF NOT EXISTS actuarial;
USE actuarial;

-- 2. Tabla: USERS (Tomadores / Asegurados)
-- Representa a los clientes titulares de las pólizas de la compañía.
CREATE TABLE users (
    -- Identificador único autoincremental para cada asegurado
    id_users INT AUTO_INCREMENT PRIMARY KEY,
    
    -- Datos identificativos
    nombre VARCHAR(40) NOT NULL,
    apellido VARCHAR(40) NOT NULL,
    
    -- Fecha de nacimiento (fundamental para tarificación por tramos de edad)
    fechanacimiento DATE NOT NULL,
    
    -- DNI: Longitud fija de 9 caracteres y único en el sistema
    dni CHAR(9) UNIQUE NOT NULL,
    
    -- Antigüedad de carnet en años (variable clave de riesgo / recargo novel)
    antiguedadcarnet INT NOT NULL,
    
    -- Código postal para segmentación de riesgo geográfico
    codigopostal VARCHAR(5) NOT NULL,
    
    -- Restricciones de integridad (Constraints):
    -- a) La antigüedad no puede ser negativa (un conductor novel empieza en 0)
    CONSTRAINT check_antiguedad CHECK (antiguedadcarnet >= 0),
    
    -- b) Obliga a que el DNI tenga estrictamente 9 caracteres
    CONSTRAINT check_dni CHECK (CHAR_LENGTH(dni) = 9)
);
