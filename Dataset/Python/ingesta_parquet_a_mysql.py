#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ingesta_parquet_a_mysql.py

Lee TODOS los archivos .parquet ubicados en el MISMO directorio del script
y los carga en la tabla MySQL `stage_vuelos` (staging), aplicando:
- Mapeo de nombres EN->ES (estricto por defecto).
- Columnas faltantes -> NULL (según el esquema objetivo).
- Reordenamiento de columnas al orden exacto de la tabla destino.
- Inserción por lotes (executemany) con PyMySQL.
- Progreso con tqdm.
- Traza por corrida con `ingest_batch_id` (timestamp) y `source_file`.

Ver detalles dentro del archivo.
"""
import os, math, hashlib
from pathlib import Path
from datetime import datetime
from typing import List, Dict, Any, Tuple

import numpy as np
import pandas as pd
import pymysql
from tqdm import tqdm

# ============ CONFIG (hardcoded) ============
DB_HOST = "localhost"
DB_PORT = 3306
DB_USER = "root"
DB_PASS = "root"
DB_NAME = "Gamatron_Zona_Staging"
TABLE   = "stage_vuelos"

CHUNK_SIZE_ROWS = 100_000
FAIL_FAST = False
STRICT_MAPPING = True
COMPUTE_ROW_HASH = False

# ============ Esquema destino ============
DEST_COLS_ES: List[str] = [
    "ingest_batch_id", "source_file", "row_hash", "is_valid", "error_reason",
    "fecha_vuelo", "aerolinea", "origen", "destino", "cancelado", "desviado",
    "hora_prog_salida_hhmm", "hora_real_salida_hhmm",
    "retraso_salida_minutos", "retraso_salida_min",
    "hora_real_llegada_hhmm", "retraso_llegada_minutos",
    "tiempo_en_aire_min", "tiempo_prog_vuelo_min", "tiempo_real_vuelo_min",
    "distancia_millas",
    "anio", "trimestre", "mes", "dia_mes", "dia_semana",
    "aerolinea_mkt", "socios_codcomp", "aerolinea_mkt_dot_id",
    "aerolinea_mkt_iata", "vuelo_mkt_numero",
    "aerolinea_operadora", "aerolinea_op_dot_id",
    "aerolinea_op_iata", "matricula_avion", "vuelo_op_numero",
    "origen_airport_id", "origen_airport_seq_id", "origen_city_market_id",
    "origen_ciudad", "origen_estado", "origen_estado_fips",
    "origen_estado_nombre", "origen_wac",
    "destino_airport_id", "destino_airport_seq_id", "destino_city_market_id",
    "destino_ciudad", "destino_estado", "destino_estado_fips",
    "destino_estado_nombre", "destino_wac",
    "salida_retraso_15", "grupo_retraso_salida", "bloque_hora_salida",
    "taxi_salida_min", "ruedas_arriba_hhmm", "ruedas_abajo_hhmm",
    "taxi_llegada_min", "hora_prog_llegada_hhmm", "retraso_llegada_min",
    "llegada_retraso_15", "grupo_retraso_llegada", "bloque_hora_llegada",
    "grupo_distancia", "aterrizajes_divertidos",
]

MAP_EN_ES: Dict[str, str] = {
    "FlightDate": "fecha_vuelo",
    "Airline": "aerolinea",
    "Origin": "origen",
    "Dest": "destino",
    "Cancelled": "cancelado",
    "Diverted": "desviado",
    "CRSDepTime": "hora_prog_salida_hhmm",
    "DepTime": "hora_real_salida_hhmm",
    "DepDelayMinutes": "retraso_salida_minutos",
    "DepDelay": "retraso_salida_min",
    "ArrTime": "hora_real_llegada_hhmm",
    "ArrDelayMinutes": "retraso_llegada_minutos",
    "AirTime": "tiempo_en_aire_min",
    "CRSElapsedTime": "tiempo_prog_vuelo_min",
    "ActualElapsedTime": "tiempo_real_vuelo_min",
    "Distance": "distancia_millas",
    "Year": "anio",
    "Quarter": "trimestre",
    "Month": "mes",
    "DayofMonth": "dia_mes",
    "DayOfWeek": "dia_semana",
    "Marketing_Airline_Network": "aerolinea_mkt",
    "Operated_or_Branded_Code_Share_Partners": "socios_codcomp",
    "DOT_ID_Marketing_Airline": "aerolinea_mkt_dot_id",
    "IATA_Code_Marketing_Airline": "aerolinea_mkt_iata",
    "Flight_Number_Marketing_Airline": "vuelo_mkt_numero",
    "Operating_Airline": "aerolinea_operadora",
    "DOT_ID_Operating_Airline": "aerolinea_op_dot_id",
    "IATA_Code_Operating_Airline": "aerolinea_op_iata",
    "Tail_Number": "matricula_avion",
    "Flight_Number_Operating_Airline": "vuelo_op_numero",
    "OriginAirportID": "origen_airport_id",
    "OriginAirportSeqID": "origen_airport_seq_id",
    "OriginCityMarketID": "origen_city_market_id",
    "OriginCityName": "origen_ciudad",
    "OriginState": "origen_estado",
    "OriginStateFips": "origen_estado_fips",
    "OriginStateName": "origen_estado_nombre",
    "OriginWac": "origen_wac",
    "DestAirportID": "destino_airport_id",
    "DestAirportSeqID": "destino_airport_seq_id",
    "DestCityMarketID": "destino_city_market_id",
    "DestCityName": "destino_ciudad",
    "DestState": "destino_estado",
    "DestStateFips": "destino_estado_fips",
    "DestStateName": "destino_estado_nombre",
    "DestWac": "destino_wac",
    "DepDel15": "salida_retraso_15",
    "DepartureDelayGroups": "grupo_retraso_salida",
    "DepTimeBlk": "bloque_hora_salida",
    "TaxiOut": "taxi_salida_min",
    "WheelsOff": "ruedas_arriba_hhmm",
    "WheelsOn": "ruedas_abajo_hhmm",
    "TaxiIn": "taxi_llegada_min",
    "CRSArrTime": "hora_prog_llegada_hhmm",
    "ArrDelay": "retraso_llegada_min",
    "ArrDel15": "llegada_retraso_15",
    "ArrivalDelayGroups": "grupo_retraso_llegada",
    "ArrTimeBlk": "bloque_hora_llegada",
    "DistanceGroup": "grupo_distancia",
    "DivAirportLandings": "aterrizajes_divertidos",
}

AUTO_OR_GENERATED = {"stage_id", "ingest_date", "anio_vuelo", "load_ts"}

def get_ingest_batch_id() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S")

def hhmm_to_int_safe(val):
    if val is None or (isinstance(val, float) and math.isnan(val)):
        return None
    try:
        iv = int(val)
        if iv < 0:
            return None
        return iv
    except Exception:
        try:
            s = str(val).strip()
            if not s:
                return None
            return int(float(s))
        except Exception:
            return None

def flag01(val):
    if val is None or (isinstance(val, float) and math.isnan(val)):
        return None
    if isinstance(val, (bool, np.bool_)):
        return int(val)
    try:
        f = float(val)
        if math.isnan(f):
            return None
        return 1 if f >= 0.5 else 0
    except Exception:
        s = str(val).strip().lower()
        if s in {"1", "true", "t", "yes", "y"}:
            return 1
        if s in {"0", "false", "f", "no", "n"}:
            return 0
        return None

def compute_row_hash_tuple(values):
    h = hashlib.sha256()
    parts = []
    for v in values:
        if v is None:
            parts.append("")
        elif isinstance(v, (datetime, np.datetime64, pd.Timestamp)):
            parts.append(pd.Timestamp(v).strftime("%Y-%m-%d %H:%M:%S.%f"))
        else:
            parts.append(str(v))
    h.update("|".join(parts).encode("utf-8"))
    return h.digest()

def list_parquet_files_here() -> list[Path]:
    here = Path(__file__).resolve().parent
    return sorted(here.glob("*.parquet"))

def open_db():
    return pymysql.connect(
        host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASS,
        database=DB_NAME, charset="utf8mb4", autocommit=False
    )

def build_insert_sql(table: str, cols: List[str]) -> str:
    placeholders = ", ".join(["%s"] * len(cols))
    cols_sql = ", ".join([f"`{c}`" for c in cols])
    return f"INSERT INTO `{table}` ({cols_sql}) VALUES ({placeholders})"

def prepare_dataframe(df: pd.DataFrame, source_file: str, ingest_batch_id: str) -> pd.DataFrame:
    en_cols = list(df.columns)
    unknown = [c for c in en_cols if c not in MAP_EN_ES]
    if unknown and STRICT_MAPPING:
        raise ValueError(f"Columnas EN sin mapeo (STRICT_MAPPING=True): {unknown}")

    df = df.rename(columns=MAP_EN_ES)

    df["ingest_batch_id"] = ingest_batch_id
    df["source_file"] = source_file
    df["is_valid"] = 1
    df["error_reason"] = None

    for col in DEST_COLS_ES:
        if col not in df.columns:
            df[col] = pd.NA

    if "fecha_vuelo" in df.columns:
        try:
            df["fecha_vuelo"] = pd.to_datetime(df["fecha_vuelo"], errors="coerce")
        except Exception:
            df["fecha_vuelo"] = pd.NaT

    for c in ["hora_prog_salida_hhmm", "hora_real_salida_hhmm",
              "hora_real_llegada_hhmm", "hora_prog_llegada_hhmm",
              "ruedas_arriba_hhmm", "ruedas_abajo_hhmm"]:
        if c in df.columns:
            df[c] = df[c].map(hhmm_to_int_safe)

    for c in ["cancelado", "desviado", "salida_retraso_15", "llegada_retraso_15"]:
        if c in df.columns:
            df[c] = df[c].map(flag01)

    if COMPUTE_ROW_HASH:
        business_cols = [c for c in DEST_COLS_ES if c not in {"ingest_batch_id","source_file","row_hash","is_valid","error_reason"}]
        for c in business_cols:
            if c not in df.columns:
                df[c] = pd.NA
        df["row_hash"] = [
            compute_row_hash_tuple(tuple(rec[c] for c in business_cols))
            for _, rec in df.iterrows()
        ]
    else:
        df["row_hash"] = None

    df = df[DEST_COLS_ES]
    return df

def df_to_tuples(df: pd.DataFrame):
    values = df.replace({np.nan: None}).where(pd.notnull(df), None).values.tolist()
    return [tuple(row) for row in values]

def insert_chunk(cur, sql: str, rows):
    cur.executemany(sql, rows)

def set_fast_session_settings(cur):
    try: cur.execute("SET SESSION sql_log_bin = 0")
    except Exception: pass
    try: cur.execute("SET SESSION unique_checks = 0")
    except Exception: pass
    try: cur.execute("SET SESSION foreign_key_checks = 0")
    except Exception: pass

def main():
    here = Path(__file__).resolve().parent
    files = list_parquet_files_here()
    if not files:
        print(f"[ERROR] No se encontraron archivos .parquet en: {here}")
        return

    ingest_batch_id = datetime.now().strftime("%Y%m%d_%H%M%S")
    print(f"== Ingesta Parquet -> MySQL ==")
    print(f"Destino: {DB_NAME}.{TABLE}")
    print(f"Archivos: {len(files)}")
    print(f"ingest_batch_id: {ingest_batch_id}\n")

    sql = build_insert_sql(TABLE, DEST_COLS_ES)

    conn = open_db()
    try:
        cur = conn.cursor()
        set_fast_session_settings(cur)

        for fp in files:
            fname = fp.name
            print(f"-- Procesando: {fname}")
            df = pd.read_parquet(fp)

            df = prepare_dataframe(df, source_file=fname, ingest_batch_id=ingest_batch_id)

            total = len(df)
            if total == 0:
                print("  (sin filas)")
                continue

            n_chunks = math.ceil(total / CHUNK_SIZE_ROWS)
            with tqdm(total=total, desc=f"Insertando {fname}", unit="fila") as pbar:
                for i in range(n_chunks):
                    start = i * CHUNK_SIZE_ROWS
                    end = min((i + 1) * CHUNK_SIZE_ROWS, total)
                    sub = df.iloc[start:end]
                    rows = df_to_tuples(sub)
                    try:
                        insert_chunk(cur, sql, rows)
                        conn.commit()
                    except Exception as e:
                        conn.rollback()
                        print(f"  [ERROR] inserción {start}-{end}: {e}")
                        if FAIL_FAST:
                            raise
                    pbar.update(len(sub))
            print(f"  OK: {total} filas")

    finally:
        try:
            conn.close()
        except Exception:
            pass

    print("\n✅ Proceso completado.")

if __name__ == "__main__":
    main()
