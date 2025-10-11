SELECT DISTINCT
	vuelo_mkt_numero AS numeroVueloComercial,
	vuelo_op_numero  AS numeroVueloOperacional
FROM stage_vuelos;

SELECT 
	COUNT(*) AS total_registros,
	SUM(vuelo_mkt_numero = vuelo_op_numero) AS iguales,
	SUM(vuelo_mkt_numero <> vuelo_op_numero) AS diferentes
FROM stage_vuelos;

SELECT DISTINCT
  vuelo_mkt_numero,
  vuelo_op_numero
FROM stage_vuelos
WHERE vuelo_mkt_numero <> vuelo_op_numero;
