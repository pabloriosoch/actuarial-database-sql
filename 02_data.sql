      -- =============================================================================
      -- PROYECTO: Base de Datos Actuarial para Seguros de Autos (AutoRisk DB)
      -- SCRIPT 02: Población de Datos de Prueba (DML - Data Manipulation Language)
      -- =============================================================================
      
      
      -- -----------------------------------------------------------------------------
      -- 1. ACTIVACIÓN DE BASE DE DATOS
      -- -----------------------------------------------------------------------------

USE actuarial;

      -- -----------------------------------------------------------------------------
      -- 2. INSERCIÓN: users (Cartera de Asegurados / Tomadores)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN DEL MODELO DE RIESGO:
      -- Se genera una cartera heterogénea de 20 asegurados para simular una base de
      -- tarificación actuarial real, combinando tres variables clave de riesgo:
      --
      -- 1. SEGMENTACIÓN GEOGRÁFICA (codigopostal):
      --    - '00001' y '00002': Áreas urbanas (alta densidad de tráfico, mayor 
      --      frecuencia de siniestros leves como alcances o roces).
      --    - '00003', '00004' y '00005': Zonas rurales / pueblos (menor densidad
      --      de tráfico, baja frecuencia siniestral pero potencial severidad media mayor).
      --
      -- 2. FACTOR EDAD Y EXPERIENCIA (fechanacimiento y antiguedadcarnet):
      --    - Conductores Noveles / Jóvenes (0 a 3 años de carnet): Perfil con 
      --      recargo actuarial por inexperiencia (ej. Lucía Navarro con 0 años).
      --    - Conductores Medios (4 a 15 años de carnet): Perfil estándar.
      --    - Conductores Expertos / Senior (> 15 años de carnet): Menor probabilidad
      --      teórica de siniestro por falta de pericia.
      --
      -- 3. INTEGRIDAD DE DATOS (DNI):
      --    - Se asegura que cada registro tenga una cadena única (UNIQUE) de 
      --      exactamente 9 caracteres, cumpliendo la restricción 'check_dni'.

insert into users (nombre, apellido, fechanacimiento, dni, antiguedadcarnet, codigopostal) values
('Pablo', 'Rios', '2003-04-17', '12345678P', 3, '00001'),
('Alejandro', 'Valdelomar', '2003-06-02', '11121112A', 4, '00001'),
('Raul', 'Carmona', '2003-05-05', '09030903R', 5, '00003'),
('Gil', 'Marin', '1950-05-05', '55555555G', 40, '00003'),
('Jose', 'Mourinho', '1963-01-26', '87654321J', 33, '00004'),
('Carlos', 'Saez', '2004-03-15', '12345678A', 1, '00002'),
('Laura', 'Gomez', '1990-07-22', '23456789B', 14, '00002'),
('Javier', 'Fernandez', '2001-09-12', '45678901D', 3, '00004'),
('Marta', 'Ruiz', '1975-11-05', '34567890C', 30, '00005'),
('Elena', 'Torres', '1985-01-30', '56789012E', 18, '00005'),
('Sergio', 'Ramos', '1986-03-30', '99887766S', 20, '00001'),
('Luka', 'Modric', '1985-09-09', '88776655M', 19, '00001'),
('Lucia', 'Navarro', '2005-02-14', '77665544N', 0, '00002'), -- Conductora novel pura (0 años)
('Adrian', 'Cano', '1998-11-20', '66554433C', 6, '00002'),
('Diego', 'Simeone', '1970-04-28', '55443322D', 35, '00003'),
('Sara', 'Mendez', '2002-08-10', '44332211S', 2, '00003'),
('Fernando', 'Alonso', '1981-07-29', '33221100F', 25, '00004'),
('Paula', 'Herrera', '1995-12-03', '22110099H', 9, '00004'),
('Marcos', 'Perez', '2004-10-05', '11009988P', 1, '00005'),
('Carmen', 'Vidal', '1968-06-18', '00998877V', 38, '00005');


      -- -----------------------------------------------------------------------------
      -- 3. INSERCIÓN: coberturas (Catálogo de Garantías)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN DEL MODELO TÉCNICO:
      -- Esta tabla actúa como maestro o diccionario de coberturas que la compañía ofrece.
      -- No depende de ninguna otra tabla previa, por lo que se puebla antes de asignar
      -- contratos específicos.
      --
      -- DECISIONES Y CAMPOS:
      -- 1. CÓDIGO NEMOTÉCNICO (codigo):
      --    - Claves estandarizadas en mayúsculas (ej. 'RC_OBLIG', 'LUNAS', 'TODO_RIESGO')
      --      que permiten filtrar en consultas analíticas sin lidiar con variaciones de texto.
      --    - Respeta la restricción UNIQUE definida en el esquema DDL.
      --
      -- 2. DESCRIPCIÓN COMERCIAL (nombre):
      --    - Etiqueta legible destinada a la documentación contractual y atención al cliente.
      --
      -- 3. LÍMITE DE INDEMNIZACIÓN (limite_indemnizacion):
      --    - Capital máximo asegurado / suma asegurada por evento.
      --    - Las coberturas de Responsabilidad Civil cuentan con límites legales elevados
      --      (50.000.000,00 €) para daños corporales/materiales a terceros.
      --    - Coberturas específicas como Lunas, Robo, Incendio o Daños Propios tienen
      --      topes monetarios acordes al valor medio de reposición o reparación del vehículo.
      --    - Todos los valores son estrictamente mayores que 0, cumpliendo 'check_indemnizacion'.
      -- -----------------------------------------------------------------------------

INSERT INTO coberturas (codigo, nombre, limite_indemnizacion) VALUES
('RC_OBLIG', 'Responsabilidad Civil Obligatoria', 50000000.00),
('RC_VOLUNT', 'Responsabilidad Civil Voluntaria', 50000000.00),
('LUNAS', 'Rotura de Lunas', 3000.00),
('ROBO', 'Robo Total y Parcial', 30000.00),
('INCENDIO', 'Incendio del Vehículo', 30000.00),
('TODO_RIESGO', 'Daños Propios (Todo Riesgo)', 50000.00);
