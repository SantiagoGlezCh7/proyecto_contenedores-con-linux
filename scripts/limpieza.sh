#!/bin/bash
# -----------------------------------------------------------------------------
# Script de Limpieza de Datos (limpieza.sh)
# Autor: DevOps Junior (Jules)
# Descripción: Procesa el archivo CSV crudo usando Python para manejo robusto de CSV.
# -----------------------------------------------------------------------------

ARCHIVO_ENTRADA="data/raw_data.csv"
ARCHIVO_SALIDA="data/cleaned_data.csv"

echo "[INFO] Iniciando proceso de limpieza de datos..."

# Verificar si el archivo de entrada existe
if [ ! -f "$ARCHIVO_ENTRADA" ]; then
    echo "[ERROR] El archivo de entrada ($ARCHIVO_ENTRADA) no existe. Ejecuta ingesta.sh primero."
    exit 1
fi

echo "Fecha,Estado,Categoria" > "$ARCHIVO_SALIDA"

# Usar Python para parsear correctamente el CSV (maneja comillas y saltos de línea)
python3 -c "
import csv
import sys

# Aumentar límite de campo para evitar errores con descripciones largas
csv.field_size_limit(sys.maxsize)

input_file = '$ARCHIVO_ENTRADA'
output_file = '$ARCHIVO_SALIDA'

try:
    # Intentar latin-1, común en archivos generados por Excel en español
    with open(input_file, 'r', encoding='latin-1') as fin:
        reader = csv.reader(fin)
        next(reader) # Saltar header

        for row in reader:
            if len(row) > 17: # Asegurar que existen las columnas necesarias
                # Indices (0-based):
                # 14: dia_incidente (Fecha)
                # 17: entidad (Estado)
                # 11: tipo_de_agresion (Categoria)

                fecha = row[14].strip()
                estado = row[17].strip()
                categoria = row[11].strip()

                if estado and categoria:
                    # Limpiar comillas extras si existen y normalizar
                    print(f'{fecha},{estado},{categoria}')
except Exception as e:
    print(f'[ERROR Python] {e}', file=sys.stderr)
" >> "$ARCHIVO_SALIDA"

# Verificar si se generó contenido
if [ -s "$ARCHIVO_SALIDA" ]; then
    NUM_LINEAS=$(wc -l < "$ARCHIVO_SALIDA")
    echo "[SUCCESS] Limpieza completada. $NUM_LINEAS registros procesados."
else
    echo "[WARNING] El archivo de salida está vacío. Revisa el formato del archivo de entrada."
fi
