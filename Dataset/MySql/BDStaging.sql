CREATE DATABASE Gamatron_Zona_Staging;
USE Gamatron_Zona_Staging;

-- consultar campos de aerolineas *********************
SELECT
	aerolinea, 
	aerolinea_mkt,
	socios_codcomp, -- NO
	aerolinea_mkt_dot_id,
	aerolinea_mkt_iata,
	vuelo_mkt_numero,
	aerolinea_operadora,
	aerolinea_op_dot_id,
	aerolinea_op_iata,
    matricula_avion -- NO?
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

