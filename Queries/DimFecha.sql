-- =============================================
-- Script definitivo para poblar DimFecha
-- Rango: 2017-01-01 al 2027-12-31
-- Compatible con MySQL 8.0+
-- =============================================

SET SQL_SAFE_UPDATES = 0;
DELETE FROM DimFecha;
SET SQL_SAFE_UPDATES = 1;

-- Limpia (si lo necesitas); si tienes modo seguro, desactívalo temporalmente
-- SET SQL_SAFE_UPDATES = 0;
-- DELETE FROM DimFecha;
-- SET SQL_SAFE_UPDATES = 1;

INSERT INTO DimFecha (
  fechaKey, fecha, anio, mes, dia, trimestre, nombreMes, diaSemana, nombreDia, esFinSemana
)
SELECT
  DATE_FORMAT(DATE_ADD('2017-01-01', INTERVAL seq DAY), '%Y%m%d') AS fechaKey,
  DATE_ADD('2017-01-01', INTERVAL seq DAY)                         AS fecha,
  YEAR(DATE_ADD('2017-01-01', INTERVAL seq DAY))                   AS anio,
  MONTH(DATE_ADD('2017-01-01', INTERVAL seq DAY))                  AS mes,
  DAY(DATE_ADD('2017-01-01', INTERVAL seq DAY))                    AS dia,
  QUARTER(DATE_ADD('2017-01-01', INTERVAL seq DAY))                AS trimestre,
  CASE MONTH(DATE_ADD('2017-01-01', INTERVAL seq DAY))
    WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
    WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
    WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
    WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
  END AS nombreMes,
  DAYOFWEEK(DATE_ADD('2017-01-01', INTERVAL seq DAY)) AS diaSemana,
  CASE DAYOFWEEK(DATE_ADD('2017-01-01', INTERVAL seq DAY))
    WHEN 1 THEN 'Domingo' WHEN 2 THEN 'Lunes' WHEN 3 THEN 'Martes'
    WHEN 4 THEN 'Miércoles' WHEN 5 THEN 'Jueves' WHEN 6 THEN 'Viernes'
    WHEN 7 THEN 'Sábado'
  END AS nombreDia,
  CASE WHEN DAYOFWEEK(DATE_ADD('2017-01-01', INTERVAL seq DAY)) IN (1,7) THEN 1 ELSE 0 END AS esFinSemana
FROM (
  /* Generador de números 0..9999 (suficiente para 4018 días) sin CTE */
  SELECT u + t*10 + h*100 + th*1000 AS seq
  FROM (SELECT 0 u UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS U
  CROSS JOIN (SELECT 0 t UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
              UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS T
  CROSS JOIN (SELECT 0 h UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
              UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS H
  CROSS JOIN (SELECT 0 th UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
              UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS TH
) nums
WHERE seq <= DATEDIFF('2027-12-31','2017-01-01')
ORDER BY fecha;
