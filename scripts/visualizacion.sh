#!/bin/bash
# -----------------------------------------------------------------------------
# Script de Visualización de Datos (visualizacion.sh)
# Autor: DevOps Junior (Jules)
# Descripción: Genera estadísticas resumidas para la visualización en la web.
# -----------------------------------------------------------------------------

ARCHIVO_ENTRADA="data/cleaned_data.csv"
ARCHIVO_SALIDA="data/stats.json"

echo "[INFO] Iniciando proceso de generación de estadísticas..."

# Verificar si el archivo de entrada existe
if [ ! -f "$ARCHIVO_ENTRADA" ]; then
    echo "[ERROR] El archivo de entrada ($ARCHIVO_ENTRADA) no existe. Ejecuta limpieza.sh primero."
    exit 1
fi

# Generar un JSON con el conteo de incidentes por Estado
# 1. Ignorar header (NR>1)
# 2. Extraer la columna Estado ($2)
# 3. Ordenar (sort) para usar uniq
# 4. Contar ocurrencias (uniq -c)
# 5. Formatear como objeto JSON: { "estado": "CDMX", "cantidad": 5 }
# 6. Unir en un array JSON

echo "[" > "$ARCHIVO_SALIDA"

# Procesar datos y generar JSON
tail -n +2 "$ARCHIVO_ENTRADA" | cut -d',' -f2 | sort | uniq -c | sort -nr | \
awk '{
    # $1 es la cantidad, $2 en adelante es el nombre del estado (puede tener espacios)
    count = $1;
    $1 = "";
    estado = substr($0, 2); # Eliminar el espacio inicial
    printf "  { \"estado\": \"%s\", \"cantidad\": %d },\n", estado, count
}' | sed '$s/,$//' >> "$ARCHIVO_SALIDA"
# El sed final elimina la coma del último elemento para cumplir el estándar JSON

echo "]" >> "$ARCHIVO_SALIDA"

echo "[SUCCESS] Estadísticas generadas en: $ARCHIVO_SALIDA"
cat "$ARCHIVO_SALIDA"
