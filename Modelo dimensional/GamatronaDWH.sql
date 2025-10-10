-- =========================================
-- VARIANTE B (MariaDB / compat): SIN particiones, mismo diseño
-- =========================================
CREATE DATABASE IF NOT EXISTS GamatronDataWareHouse;
USE GamatronDataWareHouse;

-- DimFecha
CREATE TABLE DimFecha (
  fechaKey        INT          NOT NULL COMMENT 'original: fechaKey; source: calendario derivado (yyyymmdd)',
  fecha           DATE         NOT NULL COMMENT 'original: fecha; source: calendario derivado',
  anio            SMALLINT     NOT NULL COMMENT 'original: anio; source: calendario derivado',
  mes             TINYINT      NOT NULL COMMENT 'original: mes; source: calendario derivado (1..12)',
  dia             TINYINT      NOT NULL COMMENT 'original: dia; source: calendario derivado (1..31)',
  trimestre       TINYINT      NOT NULL COMMENT 'original: trimestre; source: calendario derivado (1..4)',
  nombreMes       VARCHAR(15)  NOT NULL COMMENT 'original: nombre_mes; source: calendario derivado',
  diaSemana       TINYINT      NOT NULL COMMENT 'original: dia_semana; source: calendario derivado (1..7)',
  nombreDia       VARCHAR(12)  NOT NULL COMMENT 'original: nombre_dia; source: calendario derivado',
  esFinSemana     TINYINT      NOT NULL COMMENT 'original: es_fin_semana; source: calendario derivado (0/1)',
  PRIMARY KEY (fechaKey),
  KEY ix_dimFecha_anio_mes (anio, mes),
  KEY ix_dimFecha_semana (diaSemana)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- DimHora
CREATE TABLE DimHora (
  horaKey  SMALLINT NOT NULL COMMENT 'original: horaKey; source: calendario derivado (HHMM 0..2359)',
  hhmm     CHAR(4)  NOT NULL COMMENT 'original: hhmm; source: calendario derivado (HHMM zero-padded)',
  hora     TINYINT  NOT NULL COMMENT 'original: hora; source: calendario derivado (0..23)',
  minuto   TINYINT  NOT NULL COMMENT 'original: minuto; source: calendario derivado (0..59)',
  PRIMARY KEY (horaKey),
  UNIQUE KEY uq_dimHora_hhmm (hhmm),
  KEY ix_dimHora_hora (hora),
  KEY ix_dimHora_minuto (minuto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- DimAerolinea
CREATE TABLE DimAerolinea (
  aerolineaKey             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreAerolinea          VARCHAR(41) NOT NULL COMMENT 'source: Airline; original: aerolinea',
  codigoIataMarketing      VARCHAR(6)  NOT NULL COMMENT 'source: IATA_Code_Marketing_Airline; original: aerolinea_mkt_iata',
  dotIdAerolineaMarketing  INT         NOT NULL COMMENT 'source: DOT_ID_Marketing_Airline; original: aerolinea_mkt_dot_id',
  sociosCodigoCompartido   VARCHAR(20) NOT NULL COMMENT 'source: Operated_or_Branded_Code_Share_Partners; original: socios_codcomp',
  PRIMARY KEY (aerolineaKey),
  UNIQUE KEY uq_dimAerolinea_iata_dotid (codigoIataMarketing, dotIdAerolineaMarketing),
  KEY ix_dimAerolinea_iata (codigoIataMarketing),
  KEY ix_dimAerolinea_nombre (nombreAerolinea)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- DimVuelo
CREATE TABLE DimVuelo (
  vueloKey               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  numeroVueloMarketing   MEDIUMINT      NOT NULL COMMENT 'source: Flight_Number_Marketing_Airline; original: vuelo_mkt_numero',
  numeroVueloOperacional MEDIUMINT      NOT NULL COMMENT 'source: Flight_Number_Operating_Airline; original: vuelo_op_numero',
  matriculaAvion         VARCHAR(30)    NOT NULL COMMENT 'source: Tail_Number; original: matricula_avion',
  bloqueHoraSalida       VARCHAR(11)    NOT NULL COMMENT 'source: DepTimeBlk; original: bloque_hora_salida',
  bloqueHoraLlegada      VARCHAR(11)    NOT NULL COMMENT 'source: ArrTimeBlk; original: bloque_hora_llegada',
  grupoDistancia         TINYINT        NOT NULL COMMENT 'source: DistanceGroup (int); original: grupo_distancia',
  PRIMARY KEY (vueloKey),
  KEY ix_dimVuelo_num_mkt (numeroVueloMarketing),
  KEY ix_dimVuelo_num_op (numeroVueloOperacional),
  KEY ix_dimVuelo_matricula (matriculaAvion),
  KEY ix_dimVuelo_bloques (bloqueHoraSalida, bloqueHoraLlegada),
  KEY ix_dimVuelo_grupoDist (grupoDistancia)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- DimAeropuertoOrigen
CREATE TABLE DimAeropuertoOrigen (
  aeropuertoOrigenKey     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigoIataOrigen        VARCHAR(6)   NOT NULL COMMENT 'source: Origin; original: origen',
  idAeropuertoOrigen      INT          NOT NULL COMMENT 'source: OriginAirportID; original: origen_airport_id',
  idMercadoCiudadOrigen   INT          NOT NULL COMMENT 'source: OriginCityMarketID; original: origen_city_market_id',
  ciudadOrigen            VARCHAR(100) NOT NULL COMMENT 'source: OriginCityName; original: origen_ciudad',
  estadoOrigen            CHAR(2)      NOT NULL COMMENT 'source: OriginState; original: origen_estado',
  estadoFipsOrigen        TINYINT      NOT NULL COMMENT 'source: OriginStateFips; original: origen_estado_fips',
  nombreEstadoOrigen      VARCHAR(80)  NOT NULL COMMENT 'source: OriginStateName; original: origen_estado_nombre',
  wacOrigen               SMALLINT     NOT NULL COMMENT 'source: OriginWac; original: origen_wac',
  PRIMARY KEY (aeropuertoOrigenKey),
  UNIQUE KEY uq_dimAeroOrig_iata_airport (codigoIataOrigen, idAeropuertoOrigen),
  KEY ix_dimAeroOrig_ciudad (ciudadOrigen),
  KEY ix_dimAeroOrig_estado (estadoOrigen),
  KEY ix_dimAeroOrig_wac (wacOrigen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- DimAeropuertoDestino
CREATE TABLE DimAeropuertoDestino (
  aeropuertoDestinoKey    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigoIataDestino       VARCHAR(6)   NOT NULL COMMENT 'source: Dest; original: destino',
  idAeropuertoDestino     INT          NOT NULL COMMENT 'source: DestAirportID; original: destino_airport_id',
  idMercadoCiudadDestino  INT          NOT NULL COMMENT 'source: DestCityMarketID; original: destino_city_market_id',
  ciudadDestino           VARCHAR(100) NOT NULL COMMENT 'source: DestCityName; original: destino_ciudad',
  estadoDestino           CHAR(2)      NOT NULL COMMENT 'source: DestState; original: destino_estado',
  estadoFipsDestino       TINYINT      NOT NULL COMMENT 'source: DestStateFips; original: destino_estado_fips',
  nombreEstadoDestino     VARCHAR(80)  NOT NULL COMMENT 'source: DestStateName; original: destino_estado_nombre',
  wacDestino              SMALLINT     NOT NULL COMMENT 'source: DestWac; original: destino_wac',
  PRIMARY KEY (aeropuertoDestinoKey),
  UNIQUE KEY uq_dimAeroDest_iata_airport (codigoIataDestino, idAeropuertoDestino),
  KEY ix_dimAeroDest_ciudad (ciudadDestino),
  KEY ix_dimAeroDest_estado (estadoDestino),
  KEY ix_dimAeroDest_wac (wacDestino)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- FactVuelo (SIN particiones para compatibilidad)
CREATE TABLE FactVuelo (
  vueloKey              BIGINT UNSIGNED NOT NULL COMMENT 'FK -> DimVuelo',
  aerolineaMarketingKey BIGINT UNSIGNED NOT NULL COMMENT 'FK -> DimAerolinea',
  aerolineaOperadoraKey BIGINT UNSIGNED NOT NULL COMMENT 'FK -> DimAerolinea',
  aeropuertoOrigenKey   BIGINT UNSIGNED NOT NULL COMMENT 'FK -> DimAeropuertoOrigen',
  aeropuertoDestinoKey  BIGINT UNSIGNED NOT NULL COMMENT 'FK -> DimAeropuertoDestino',
  fechaVueloKey         INT             NOT NULL COMMENT 'FK -> DimFecha',
  horaSalidaKey         SMALLINT        NOT NULL COMMENT 'FK -> DimHora',
  horaLlegadaKey        SMALLINT        NOT NULL COMMENT 'FK -> DimHora',

  cancelado             TINYINT         NOT NULL COMMENT 'original: cancelado; source: Cancelled; 1 si el vuelo fue cancelado, 0 si no',
  desviado              TINYINT         NOT NULL COMMENT 'original: desviado; source: Diverted; 1 si el vuelo fue desviado, 0 si no',
  aterrizajesDivertidos SMALLINT        NOT NULL COMMENT 'original: aterrizajes_divertidos; source: DivArrAirportLandings; número de aterrizajes alternos (0,1,2,...)',

  retrasoSalidaMinutos  SMALLINT        NOT NULL COMMENT 'original: retraso_salida_minutos; source: DepDelayMinutes; 0 si salió puntual o antes, positivo si salió después',
  retrasoSalidaMin      SMALLINT        NOT NULL COMMENT 'original: retraso_salida_min; source: DepDelay; negativo si despegó antes, positivo si despegó después',
  retrasoLlegadaMinutos SMALLINT        NOT NULL COMMENT 'original: retraso_llegada_minutos; source: ArrDelayMinutes; 0 si llegó puntual o antes, positivo si llegó con retraso',
  retrasoLlegadaMin     SMALLINT        NOT NULL COMMENT 'original: retraso_llegada_min; source: ArrDelay; negativo si llegó antes, positivo si llegó después',

  tiempoRealVueloMin    SMALLINT        NOT NULL COMMENT 'original: tiempo_real_vuelo_min; source: ActualElapsedTime; tiempo total (taxi_salida + en_aire + taxi_llegada)',
  tiempoProgVueloMin    SMALLINT        NOT NULL COMMENT 'original: tiempo_prog_vuelo_min; source: CRSElapsedTime; duración programada',
  taxiSalidaMin         SMALLINT        NOT NULL COMMENT 'original: taxi_salida_min; source: TaxiOut; minutos en tierra antes del despegue',
  taxiLlegadaMin        SMALLINT        NOT NULL COMMENT 'original: taxi_llegada_min; source: TaxiIn; minutos en tierra después del aterrizaje',
  distanciaMillas       MEDIUMINT       NOT NULL COMMENT 'original: distancia_millas; source: Distance; distancia del vuelo en millas',
  tiempoEnAireMin       SMALLINT        NOT NULL COMMENT 'original: tiempo_en_aire_min; source: AirTime; tiempo real en el aire',

  KEY ix_factVuelo_fk_vuelo (vueloKey),
  KEY ix_factVuelo_fk_aeromkt (aerolineaMarketingKey),
  KEY ix_factVuelo_fk_aeroop (aerolineaOperadoraKey),
  KEY ix_factVuelo_fk_aerorigen (aeropuertoOrigenKey),
  KEY ix_factVuelo_fk_aerodest (aeropuertoDestinoKey),
  KEY ix_factVuelo_fk_fecha (fechaVueloKey),
  KEY ix_factVuelo_fk_horas (horaSalidaKey, horaLlegadaKey),

  KEY ix_factVuelo_ruta_fecha (aeropuertoOrigenKey, aeropuertoDestinoKey, fechaVueloKey),
  KEY ix_factVuelo_fecha_ruta (fechaVueloKey, aeropuertoOrigenKey, aeropuertoDestinoKey),
  KEY ix_factVuelo_fecha_aeromkt (fechaVueloKey, aerolineaMarketingKey),
  KEY ix_factVuelo_fecha_aeroop (fechaVueloKey, aerolineaOperadoraKey),
  KEY ix_factVuelo_fecha_cancelado (fechaVueloKey, cancelado),
  KEY ix_factVuelo_fecha_desviado  (fechaVueloKey, desviado),

  CONSTRAINT fk_factVuelo_dimVuelo
    FOREIGN KEY (vueloKey) REFERENCES DimVuelo (vueloKey),
  CONSTRAINT fk_factVuelo_dimAeroMkt
    FOREIGN KEY (aerolineaMarketingKey) REFERENCES DimAerolinea (aerolineaKey),
  CONSTRAINT fk_factVuelo_dimAeroOp
    FOREIGN KEY (aerolineaOperadoraKey) REFERENCES DimAerolinea (aerolineaKey),
  CONSTRAINT fk_factVuelo_dimAeroOrigen
    FOREIGN KEY (aeropuertoOrigenKey) REFERENCES DimAeropuertoOrigen (aeropuertoOrigenKey),
  CONSTRAINT fk_factVuelo_dimAeroDestino
    FOREIGN KEY (aeropuertoDestinoKey) REFERENCES DimAeropuertoDestino (aeropuertoDestinoKey),
  CONSTRAINT fk_factVuelo_dimFecha
    FOREIGN KEY (fechaVueloKey) REFERENCES DimFecha (fechaKey),
  CONSTRAINT fk_factVuelo_dimHoraSalida
    FOREIGN KEY (horaSalidaKey) REFERENCES DimHora (horaKey),
  CONSTRAINT fk_factVuelo_dimHoraLlegada
    FOREIGN KEY (horaLlegadaKey) REFERENCES DimHora (horaKey)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
