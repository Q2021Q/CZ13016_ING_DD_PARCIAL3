#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
explorar_parquet.py

Lee los archivos .parquet ubicados en la misma carpeta del script y:
- Imprime y guarda en TXT la estructura de columnas (tipo + longitud máx si texto)
- Extrae una muestra de 200 registros a CSV

Requisitos:
    pip install pandas pyarrow
"""
import pandas as pd
from pathlib import Path
from io import StringIO

def dtype_is_text(series: pd.Series) -> bool:
    """Detecta si la serie es de texto (object, string dtype o category con strings)."""
    dt = str(series.dtype)
    if dt == "object":
        return True
    if "string" in dt:
        return True
    if "category" in dt:
        # Si es categórica, asumimos texto para estimar longitudes
        return True
    return False

def main():
    # Carpeta del script actual
    script_dir = Path(__file__).resolve().parent
    parquet_files = sorted(script_dir.glob("*.parquet"))

    if not parquet_files:
        print(f"[ERROR] No se encontraron archivos .parquet en: {script_dir}")
        return

    # Tomar el primer archivo para analizar estructura
    file = parquet_files[0]
    df = pd.read_parquet(file)

    # Preparar buffer para imprimir y guardar igual al TXT
    out = StringIO()
    header = "=== ESTRUCTURA DE COLUMNAS ==="
    sep = "-" * 90
    print(f"📄 Analizando archivo: {file.name}\n")
    print(header)
    print(f"{'Columna':40} | {'Tipo de dato':15} | {'Longitud máxima (si texto)'}")
    print(sep)

    out.write(f"Archivo analizado: {file.name}\n\n")
    out.write(header + "\n")
    out.write(f"{'Columna':40} | {'Tipo de dato':15} | {'Longitud máxima (si texto)'}\n")
    out.write(sep + "\n")

    for col in df.columns:
        serie = df[col]
        dtype_str = str(serie.dtype)
        max_len = ""
        if dtype_is_text(serie):
            # Convertimos a string para medir longitud; ignoramos NaN con fillna("")
            max_len = int(serie.astype("string").fillna("").str.len().max())
        line = f"{col:40} | {dtype_str:15} | {max_len}"
        print(line)
        out.write(line + "\n")

    # Guardar TXT con la estructura
    txt_path = script_dir / "estructura_parquet.txt"
    with open(txt_path, "w", encoding="utf-8") as f:
        f.write(out.getvalue())

    # Guardar muestra de 200 registros
    muestra = df.head(200)
    csv_path = script_dir / "muestra_parquet.csv"
    muestra.to_csv(csv_path, index=False, encoding="utf-8-sig")

    print(f"\n✅ Se guardó la estructura en: {txt_path}")
    print(f"✅ Se extrajeron {len(muestra)} registros de muestra a: {csv_path}")

if __name__ == "__main__":
    main()
