SELECT DISTINCT
  destino                 AS codigoIataDestino,       -- source: Dest; original: destino
  destino_airport_id      AS idAeropuertoDestino,     -- source: DestAirportID; original: destino_airport_id
  destino_city_market_id  AS idMercadoCiudadDestino,  -- source: DestCityMarketID; original: destino_city_market_id
  destino_ciudad          AS ciudadDestino,           -- source: DestCityName; original: destino_ciudad
  destino_estado          AS estadoDestino,           -- source: DestState; original: destino_estado
  destino_estado_fips     AS estadoFipsDestino,       -- source: DestStateFips; original: destino_estado_fips
  destino_estado_nombre   AS nombreEstadoDestino,     -- source: DestStateName; original: destino_estado_nombre
  destino_wac             AS wacDestino               -- source: DestWac; original: destino_wac
FROM stage_vuelos;