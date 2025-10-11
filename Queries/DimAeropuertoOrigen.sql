SELECT DISTINCT
  origen                 AS codigoIataOrigen,       -- source: Origin; original: origen
  origen_airport_id      AS idAeropuertoOrigen,     -- source: OriginAirportID; original: origen_airport_id
  origen_city_market_id  AS idMercadoCiudadOrigen,  -- source: OriginCityMarketID; original: origen_city_market_id
  origen_ciudad          AS ciudadOrigen,           -- source: OriginCityName; original: origen_ciudad
  origen_estado          AS estadoOrigen,           -- source: OriginState; original: origen_estado
  origen_estado_fips     AS estadoFipsOrigen,       -- source: OriginStateFips; original: origen_estado_fips
  origen_estado_nombre   AS nombreEstadoOrigen,     -- source: OriginStateName; original: origen_estado_nombre
  origen_wac             AS wacOrigen               -- source: OriginWac; original: origen_wac
FROM stage_vuelos;