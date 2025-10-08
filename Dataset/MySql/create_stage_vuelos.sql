-- Tabla STAGING para vuelos (Parquet 2018–2022)
CREATE TABLE IF NOT EXISTS stage_vuelos (
  -- Metacampos de staging
  stage_id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  ingest_batch_id     VARCHAR(64) NOT NULL,
  source_file         VARCHAR(512) NOT NULL,
  load_ts             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ingest_date         DATE GENERATED ALWAYS AS (DATE(load_ts)) STORED,

  -- === Campos del dataset (renombrados a español) ===
  fecha_vuelo                 DATETIME(6),            -- FlightDate (datetime64[us])
  aerolinea                   VARCHAR(41),            -- Airline (max 41)
  origen                      VARCHAR(20),             -- Origin (max 3)
  destino                     VARCHAR(20),             -- Dest (max 3)
  cancelado                   TINYINT,             -- Cancelled (bool)
  desviado                    TINYINT,             -- Diverted (bool)

  hora_prog_salida_hhmm       INT,                    -- CRSDepTime (int64 HHMM)
  hora_real_salida_hhmm       INT,                    -- DepTime (float64 -> HHMM, puede ser NULL)
  retraso_salida_minutos      DECIMAL(7,2),           -- DepDelayMinutes (float64)
  retraso_salida_min          DECIMAL(7,2),           -- DepDelay (float64)
  hora_real_llegada_hhmm      INT,                    -- ArrTime (float64 -> HHMM)
  retraso_llegada_minutos     DECIMAL(7,2),           -- ArrDelayMinutes (float64)

  tiempo_en_aire_min          DECIMAL(7,2),           -- AirTime (float64)
  tiempo_prog_vuelo_min       DECIMAL(7,2),           -- CRSElapsedTime (float64)
  tiempo_real_vuelo_min       DECIMAL(7,2),           -- ActualElapsedTime (float64)
  distancia_millas            DECIMAL(10,2),          -- Distance (float64)

  anio                         SMALLINT UNSIGNED,      -- Year (int64)
  trimestre                    TINYINT UNSIGNED,       -- Quarter (1-4)
  mes                          TINYINT UNSIGNED,       -- Month (1-12)
  dia_mes                      TINYINT UNSIGNED,       -- DayofMonth (1-31)
  dia_semana                   TINYINT UNSIGNED,       -- DayOfWeek (1-7)

  aerolinea_mkt                VARCHAR(20),             -- Marketing_Airline_Network
  socios_codcomp               VARCHAR(20),            -- Operated_or_Branded_Code_Share_Partners
  aerolinea_mkt_dot_id         BIGINT UNSIGNED,        -- DOT_ID_Marketing_Airline
  aerolinea_mkt_iata           VARCHAR(20),             -- IATA_Code_Marketing_Airline
  vuelo_mkt_numero             BIGINT UNSIGNED,        -- Flight_Number_Marketing_Airline
  aerolinea_operadora          VARCHAR(20),             -- Operating_Airline
  aerolinea_op_dot_id          BIGINT UNSIGNED,        -- DOT_ID_Operating_Airline
  aerolinea_op_iata            VARCHAR(20),             -- IATA_Code_Operating_Airline
  matricula_avion              VARCHAR(30),             -- Tail_Number
  vuelo_op_numero              BIGINT UNSIGNED,        -- Flight_Number_Operating_Airline

  origen_airport_id            BIGINT UNSIGNED,        -- OriginAirportID
  origen_airport_seq_id        BIGINT UNSIGNED,        -- OriginAirportSeqID
  origen_city_market_id        BIGINT UNSIGNED,        -- OriginCityMarketID
  origen_ciudad                VARCHAR(34),            -- OriginCityName
  origen_estado                VARCHAR(20),             -- OriginState
  origen_estado_fips           INT UNSIGNED,           -- OriginStateFips
  origen_estado_nombre         VARCHAR(46),            -- OriginStateName
  origen_wac                   INT UNSIGNED,           -- OriginWac

  destino_airport_id           BIGINT UNSIGNED,        -- DestAirportID
  destino_airport_seq_id       BIGINT UNSIGNED,        -- DestAirportSeqID
  destino_city_market_id       BIGINT UNSIGNED,        -- DestCityMarketID
  destino_ciudad               VARCHAR(34),            -- DestCityName
  destino_estado               VARCHAR(20),             -- DestState
  destino_estado_fips          INT UNSIGNED,           -- DestStateFips
  destino_estado_nombre        VARCHAR(46),            -- DestStateName
  destino_wac                  INT UNSIGNED,           -- DestWac

  salida_retraso_15            TINYINT,             -- DepDel15 (float64 0/1)
  grupo_retraso_salida         TINYINT,                -- DepartureDelayGroups (float64)
  bloque_hora_salida           VARCHAR(30),             -- DepTimeBlk
  taxi_salida_min              DECIMAL(7,2),           -- TaxiOut (float64)
  ruedas_arriba_hhmm           INT,                    -- WheelsOff (float64 -> HHMM)
  ruedas_abajo_hhmm            INT,                    -- WheelsOn (float64 -> HHMM)
  taxi_llegada_min             DECIMAL(7,2),           -- TaxiIn (float64)
  hora_prog_llegada_hhmm       INT,                    -- CRSArrTime (int64 HHMM)
  retraso_llegada_min          DECIMAL(7,2),           -- ArrDelay (float64)
  llegada_retraso_15           TINYINT,             -- ArrDel15 (float64 0/1)
  grupo_retraso_llegada        TINYINT,                -- ArrivalDelayGroups (float64)
  bloque_hora_llegada          VARCHAR(30),             -- ArrTimeBlk
  grupo_distancia              INT UNSIGNED,           -- DistanceGroup (int64)
  aterrizajes_divertidos       DECIMAL(7,2),           -- DivAirportLandings (float64)

  -- Dedupe
  row_hash BINARY(32) NULL,

  -- Bandera de calidad
  is_valid                     TINYINT NOT NULL DEFAULT 1,
  error_reason                 VARCHAR(500) NULL,

  -- Columna generada para particionar por año de vuelo
  anio_vuelo                   INT GENERATED ALWAYS AS (IFNULL(YEAR(fecha_vuelo), anio)) STORED,

  -- PRIMARY KEY (stage_id),
  PRIMARY KEY (stage_id, anio_vuelo),
  KEY ix_ingest_date (ingest_date),
  KEY ix_batch (ingest_batch_id),
  KEY ix_fecha (fecha_vuelo),
  KEY ix_anio_vuelo (anio_vuelo),
  KEY ix_origen (origen),
  KEY ix_destino (destino),
  KEY ix_rowhash (row_hash)
)
ENGINE=InnoDB
DEFAULT CHARSET = utf8mb4
COLLATE = utf8mb4_unicode_ci
PARTITION BY RANGE (anio_vuelo) (
  PARTITION p2018 VALUES LESS THAN (2019),
  PARTITION p2019 VALUES LESS THAN (2020),
  PARTITION p2020 VALUES LESS THAN (2021),
  PARTITION p2021 VALUES LESS THAN (2022),
  PARTITION p2022 VALUES LESS THAN (2023),
  PARTITION pmax  VALUES LESS THAN MAXVALUE
);
