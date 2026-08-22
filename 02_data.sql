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
      -- 3. INSERCIÓN: coberturas (Catálogo Oficial de Garantías)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN DEL MODELO DE NEGOCIO Y TÉCNICO:
      -- Esta tabla define el catálogo maestro de coberturas que la entidad aseguradora
      -- pone a disposición para estructurar las pólizas de autos.
      --
      -- 1. IDENTIFICADORES NEMOTÉCNICOS (codigo):
      --    - Se emplean siglas y términos estándar del mercado español ('RCO', 'RCV',
      --      'LUNAS', 'ROBO', 'INCENDIO', 'TODORIESGO') para simplificar las condiciones
      --      de filtrado, evitar errores tipográficos en queries analíticas y garantizar
      --      la unicidad del catálogo (restricción UNIQUE).
      --
      -- 2. LÍMITES DE INDEMNIZACIÓN Y CAPITALES ASEGURADOS (limite_indemnizacion):
      --    - Responsabilidad Civil (RCO / RCV): Fijadas en 50.000.000,00 € para reflejar
      --      el límite legal de cobertura frente a daños corporales y materiales a terceros.
      --    - Coberturas Materiales y Daños Propios (LUNAS, ROBO, INCENDIO, TODORIESGO):
      --      Fijadas entre 3.000,00 € y 50.000,00 € en función del valor medio de reposición,
      --      reparación de lunas/sensores y valor venal/nuevo de los vehículos asegurados.
      --    - Todos los importes cumplen con la restricción 'check_indemnizacion' (> 0).
      -- -----------------------------------------------------------------------------

INSERT INTO coberturas (codigo, nombre, limite_indemnizacion) VALUES
('RCO', 'Responsabilidad civil obligatoria', 50000000.00),
('RCV', 'Responsabilidad civil voluntaria', 50000000.00),
('LUNAS', 'Rotura de lunas', 3000.00),
('ROBO', 'Robo total o parcial', 30000.00),
('INCENDIO', 'Incendio del vehículo', 30000.00),
('TODORIESGO', 'Daños propios (todo riesgo)', 50000.00);
