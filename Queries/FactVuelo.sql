SELECT
	vuelo_mkt_numero,         -- para lookup
	vuelo_op_numero,          -- para lookup
	aerolinea_mkt_iata,       -- para lookup
	aerolinea_op_iata,        -- para lookup
    origen_airport_id,        -- para lookup
    destino_airport_id,       -- para lookup
    fecha_vuelo,              -- para lookup
    hora_real_salida_hhmm,    -- para lookup
    hora_real_llegada_hhmm,   -- para lookup
    hora_prog_salida_hhmm,    -- para lookup
    hora_prog_llegada_hhmm,   -- para lookup
	cancelado,
	desviado,
	aterrizajes_divertidos       AS aterrizajesDivertidos,
	retraso_salida_minutos       AS retrasoSalidaMinutos,
	retraso_salida_min           AS retrasoSalidaMin,
	retraso_llegada_minutos      AS retrasoLlegadaMinutos,
	retraso_llegada_min          AS retrasoLlegadaMin,
	tiempo_real_vuelo_min        AS tiempoRealVueloMin,
	tiempo_prog_vuelo_min        AS tiempoProgVueloMin,
	taxi_salida_min              AS taxiSalidaMin,
	taxi_llegada_min             AS taxiLlegadaMin,
	tiempo_en_aire_min           AS tiempoEnAireMin,
    distancia_millas             AS distanciaMillas
FROM stage_vuelos
