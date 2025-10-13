CREATE DATABASE Gamatron_Zona_Staging;
USE Gamatron_Zona_Staging;

-- consultar campos de aerolineas *********************
SELECT
	aerolinea,
    aerolinea_mkt_dot_id,
    aerolinea_op_dot_id,
	socios_codcomp, -- NO
	aerolinea_mkt,
	-- vuelo_mkt_numero,
    aerolinea_mkt_iata,
	aerolinea_operadora,
	aerolinea_op_iata
   -- matricula_avion -- NO?
FROM stage_vuelos
LIMIT 50;

SELECT 
aerolinea_mkt,
aerolinea_op_dot_id,
aerolinea_operadora,
aerolinea_op_iata
FROM stage_vuelos;

SELECT 
aerolinea,
aerolinea_mkt_iata,
aerolinea_mkt_dot_id,
socios_codcomp
FROM stage_vuelos;
-- **************************************************

-- consultar campos de Aeropuertos
-- ORIGEN
SELECT 
	origen,
	origen_airport_id,
	origen_airport_seq_id, -- no se considera
	origen_city_market_id,
	origen_ciudad,
	origen_estado,
	origen_estado_fips,
	origen_estado_nombre,
	origen_wac
FROM stage_vuelos;

-- DESTINO
SELECT
	destino, 
	destino_airport_id,
	destino_airport_seq_id, -- no se considera
	destino_city_market_id,
	destino_ciudad,
	destino_estado,
	destino_estado_fips,
	destino_estado_nombre,
	destino_wac
FROM stage_vuelos;

-- *************************************************************************
-- Datos descritptivos de vuelo
SELECT DISTINCT
    aerolinea_mkt_dot_id,
    aerolinea_op_dot_id,
	vuelo_mkt_numero,
	vuelo_op_numero
	-- matricula_avion,
	-- bloque_hora_salida,
	-- bloque_hora_llegada,
	-- grupo_distancia
FROM stage_vuelos;

-- ¿Existen diferencias entre números comercial y operativo?
SELECT COUNT(*) AS difs
FROM stage_vuelos
WHERE vuelo_mkt_numero <> vuelo_op_numero;
-- **************************************************************************
-- metricas
SELECT 
	cancelado,
    desviado,
	aterrizajes_divertidos,
    retraso_salida_minutos,
    retraso_salida_min,
    retraso_llegada_minutos,
    retraso_llegada_min,
    tiempo_real_vuelo_min,
    tiempo_real_vuelo_min - tiempo_prog_vuelo_min,
    taxi_salida_min, 
    taxi_llegada_min,
    distancia_millas,
    tiempo_en_aire_min,
    taxi_salida_min + tiempo_en_aire_min + taxi_llegada_min AS tiempo_total_operacion_min,
    tiempo_prog_vuelo_min
FROM stage_vuelos;
