
USE GamatronDataWareHouse;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM DimHora;
SET SQL_SAFE_UPDATES = 1;

-- Registro bolsón para DimHora
INSERT INTO DimHora (
  horaKey,
  hhmm,
  hora,
  minuto
) VALUES (
  -1,              -- Clave especial para registros desconocidos
  '----',          -- Representación textual del valor desconocido
  -1,              -- Hora desconocida
  -1               -- Minuto desconocido
);

INSERT INTO DimHora (horaKey, hhmm, hora, minuto)
SELECT
  h*100 + m                                         AS horaKey,         -- HHMM (entero 0..2359)
  LPAD(h*100 + m, 4, '0')                           AS hhmm,            -- HHMM zero-padded (CHAR(4))
  h                                                 AS hora,            -- 0..23
  m                                                 AS minuto           -- 0..59
FROM (
  -- Genera horas 0..23
  SELECT d2*10 + d1 AS h
  FROM (SELECT 0 d1 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a
  CROSS JOIN (SELECT 0 d2 UNION ALL SELECT 1 UNION ALL SELECT 2) b
  WHERE d2*10 + d1 <= 23
) H
CROSS JOIN (
  -- Genera minutos 0..59
  SELECT e2*10 + e1 AS m
  FROM (SELECT 0 e1 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) c
  CROSS JOIN (SELECT 0 e2 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
              UNION ALL SELECT 5) d
  WHERE e2*10 + e1 <= 59
) M
ORDER BY h, m;
