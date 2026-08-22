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

      -- -----------------------------------------------------------------------------
      -- 4. INSERCIÓN: polizas (Contratos Suscritos de Autos)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN:
      -- Se dan de alta 22 contratos asociados a los 20 asegurados creados en 'users':
      -- - La columna 'id_users' debe contener valores válidos del 1 al 20 (claves foráneas existentes).
      -- - Los asegurados 1 y 9 disponen de 2 vehículos asegurados (demostración de clientes multipóliza).
      -- - Los valores de 'prima' y 'bonus_malus' varían de forma realista según el perfil del conductor.
      -- -----------------------------------------------------------------------------

INSERT INTO polizas (numeropoliza, id_users, matricula, fechainicio, fechafin, prima, bonus_malus) VALUES
('POL-2025-001', 1, '1020-BBC', '2025-01-01', '2026-01-01', 820.00, 1.15),
('POL-2025-002', 1, '4455-KLP', '2025-01-10', '2026-01-10', 490.00, 1.05),
('POL-2025-003', 2, '2341-BBD', '2025-01-15', '2026-01-15', 780.00, 1.00),
('POL-2025-004', 3, '5566-DRT', '2025-02-01', '2026-02-01', 750.00, 1.10),
('POL-2025-005', 4, '3344-FGH', '2025-02-15', '2026-02-15', 360.00, 0.70),
('POL-2025-006', 5, '7712-HJK', '2025-03-01', '2026-03-01', 400.00, 0.75),
('POL-2025-007', 6, '8811-QWE', '2025-03-15', '2026-03-15', 890.00, 1.20),
('POL-2025-008', 7, '6621-LKJ', '2025-04-01', '2026-04-01', 430.00, 0.85),
('POL-2025-009', 8, '1199-ZXC', '2025-04-15', '2026-04-15', 840.00, 1.10),
('POL-2025-010', 9, '2233-YGV', '2025-05-01', '2026-05-01', 370.00, 0.70),
('POL-2025-011', 9, '8844-TFC', '2025-05-10', '2026-05-10', 510.00, 0.80),
('POL-2025-012', 10, '9955-RDX', '2025-05-20', '2026-05-20', 460.00, 0.90),
('POL-2025-013', 11, '3322-VBN', '2025-06-01', '2026-06-01', 450.00, 0.80),
('POL-2025-014', 12, '7788-MNB', '2025-06-15', '2026-06-15', 420.00, 0.75),
('POL-2025-015', 13, '4411-TRW', '2025-07-01', '2026-07-01', 1050.00, 1.25),
('POL-2025-016', 14, '9900-PLM', '2025-07-15', '2026-07-15', 520.00, 1.00),
('POL-2025-017', 15, '5533-OKN', '2025-08-01', '2026-08-01', 480.00, 0.80),
('POL-2025-018', 16, '1144-IJH', '2025-08-15', '2026-08-15', 860.00, 1.10),
('POL-2025-019', 17, '6677-UHB', '2025-09-01', '2026-09-01', 410.00, 0.75),
('POL-2025-020', 18, '7744-WAX', '2025-09-15', '2026-09-15', 470.00, 0.95),
('POL-2025-021', 19, '3366-ESZ', '2025-10-01', '2026-10-01', 910.00, 1.15),
('POL-2025-022', 20, '1299-YTR', '2025-10-15', '2026-10-15', 380.00, 0.70);


      -- -----------------------------------------------------------------------------
      -- 5. INSERCIÓN: coberturas_polizas (Asignación de Garantías - Relación N:M)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN:
      -- Esta tabla intermedia materializa la relación muchos a muchos:
      -- - id_poliza: IDs del 1 al 22 (contratos creados previamente).
      -- - id_cobertura: IDs del 1 al 6 (1=RCO, 2=RCV, 3=LUNAS, 4=ROBO, 5=INCENDIO, 6=TODORIESGO).
      --
      -- MODALIDADES ASIGNADAS SEGÚN TIPO DE SEGURO:
      -- - Terceros Básico (1, 2): RCO + RCV.
      -- - Terceros con Lunas (1, 2, 3): RCO + RCV + LUNAS.
      -- - Terceros Ampliado / Combinado (1, 2, 3, 4, 5): RCO + RCV + LUNAS + ROBO + INCENDIO.
      -- - Todo Riesgo Integral (1, 2, 3, 4, 5, 6): Todas las garantías del catálogo.
      -- -----------------------------------------------------------------------------


insert into coberturas_polizas (id_poliza,id_cobertura) values
(1,1),(1,2),(1,3),                                 -- Póliza 1: Terceros con lunas
(2,1),(2,2),                                       -- Póliza 2: Terceros
(3,1),(3,2),(3,3),(3,4),(3,5),                     -- Póliza 3: Terceros ampliado
(4,1),(4,2),(4,3),(4,4),(4,5),(4,6),               -- Póliza 4: A todo riesgo
(5,1),(5,2),                                       -- Póliza 5: Terceros
(6,1),(6,2),(6,3),                                 -- Póliza 6: Terceros con lunas
(7,1),(7,2),(7,3),(7,4),(7,5),(7,6),               -- Póliza 7: A todo riesgo
(8,1),(8,2),(8,3),                                 -- Póliza 8: Terceros con lunas
(9,1),(9,2),(9,3),(9,4),(9,5),                     -- Póliza 9: Terceros ampliado
(10,1),(10,2),                                     -- Póliza 10: Terceros
(11,1),(11,2),(11,3),                              -- Póliza 11: Terceros con lunas
(12,1),(12,2),(12,3),(12,4),(12,5),                -- Póliza 12: Terceros ampliado
(13,1),(13,2),(13,3),(13,4),(13,5),(13,6),         -- Póliza 13: A todo riesgo
(14,1),(14,2),                                     -- Póliza 14: Terceros
(15,1),(15,2),(15,3),(15,4),(15,5),(15,6),         -- Póliza 15: A todo riesgo
(16,1),(16,2),(16,3),                              -- Póliza 16: Terceros con lunas
(17,1),(17,2),(17,3),(17,4),(17,5),                -- Póliza 17: Terceros ampliado
(18,1),(18,2),(18,3),(18,4),(18,5),(18,6),         -- Póliza 18: A todo riesgo
(19,1),(19,2),                                     -- Póliza 19: Terceros
(20,1),(20,2),(20,3),                              -- Póliza 20: Terceros con lunas
(21,1),(21,2),(21,3),(21,4),(21,5),(21,6),         -- Póliza 21: A todo riesgo
(22,1),(22,2),(22,3);                              -- Póliza 22: Terceros con lunas


      -- -----------------------------------------------------------------------------
      -- 6. INSERCIÓN: siniestros (Eventos Ocurridos, Pagos y Provisiones Técnicas)
      -- -----------------------------------------------------------------------------
      -- EXPLICACIÓN ACTUARIAL Y DE NEGOCIO:
      -- Esta tabla registra los siniestros declarados durante la vigencia de las pólizas.
      -- Permite calcular las métricas fundamentales del negocio:
      --
      -- 1. COSTE TOTAL DE SINIESTROS (Total Incurred Claims):
      --    - Coste Incurrido = importe_pagado + reserva_pendiente.
      --
      -- 2. ESTADOS DE GESTIÓN Y PROVISIONES (estado):
      --    - 'CERRADO': Siniestro completamente liquidado e indemnizado. Su reserva_pendiente es 0.00 €.
      --    - 'ABIERTO': Siniestro en tramitación / peritación. Dispone de una provisión técnica
      --      (reserva_pendiente > 0) para hacer frente a indemnizaciones futuras estimadas.
      --    - 'RECHAZADO': Siniestro no cubierto por exclusión contractual (importe_pagado = 0 y reserva = 0).
      --
      -- 3. FRECUENCIA SEGÚN PERFILES DE RIESGO:
      --    - Mayor concentración de siniestros leves en asegurados jóvenes/urbanos (Pólizas 1, 7, 15).
      --    - Siniestros de severidad material media/alta en pólizas a Todo Riesgo.
      --    - Cumple con los checks definidos: importes no negativos y estados válidos ('ABIERTO','CERRADO','RECHAZADO').
      -- -----------------------------------------------------------------------------

INSERT INTO siniestros (id_poliza, fecha_siniestro, descripcion, importe_pagado, reserva_pendiente, estado) VALUES
(1, '2025-03-10', 'Impacto en estacionamiento contra columna', 450.00, 0.00, 'CERRADO'),
(1, '2025-08-19', 'Colisión por alcance trasero en vía urbana', 1250.00, 350.00, 'ABIERTO'),
(3, '2025-04-12', 'Rotura de luna delantera por gravilla', 280.00, 0.00, 'RECHAZADO'),
(4, '2025-06-25', 'Salida de vía con vuelco parcial en carretera secundaria', 4800.00, 2200.00, 'ABIERTO'),
(7, '2025-05-18', 'Raspón lateral en lateral derecho con bolardo', 650.00, 0.00, 'CERRADO'),
(8, '2025-07-02', 'Impacto en retrovisor izquierdo en aparcamiento', 180.00, 0.00, 'CERRADO'),
(12, '2025-09-04', 'Intento de sustracción y rotura de cerradura', 390.00, 0.00, 'CERRADO'),
(13, '2025-08-14', 'Colisión múltiple con daños materiales en cadena', 3200.00, 1800.00, 'ABIERTO'),
(15, '2025-09-22', 'Golpe frontal por no ceder el paso en cruce', 2100.00, 950.00, 'ABIERTO'),
(18, '2025-10-30', 'Impacto con fauna cinegética (jabalí) en carretera comarcal', 3400.00, 0.00, 'CERRADO'),
(21, '2025-11-12', 'Daños en chapa y pintura por tormenta de granizo', 1100.00, 400.00, 'RECHAZADO');
