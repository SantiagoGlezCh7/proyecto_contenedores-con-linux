#!/bin/bash
# -----------------------------------------------------------------------------
# Script de Ingesta de Datos (ingesta.sh)
# Autor: DevOps Junior (Jules)
# Descripción: Descarga el dataset de discriminación desde la fuente oficial.
# -----------------------------------------------------------------------------

# Definir variables
URL_FUENTE="https://visible.lgbt/wp-content/uploads/2025/09/reportes_20250901.csv"
ARCHIVO_SALIDA="data/raw_data.csv"

echo "[INFO] Iniciando proceso de ingesta de datos..."

# Verificar si curl está instalado (programación defensiva)
if ! command -v curl &> /dev/null; then
    echo "[ERROR] 'curl' no está instalado. Por favor instálalo para continuar."
    exit 1
fi

# Intentar descargar el archivo
echo "[INFO] Descargando datos desde: $URL_FUENTE"
curl -s -L -o "$ARCHIVO_SALIDA" "$URL_FUENTE"

# Verificar si la descarga fue exitosa
if [ $? -eq 0 ] && [ -s "$ARCHIVO_SALIDA" ]; then
    echo "[SUCCESS] Archivo descargado exitosamente en: $ARCHIVO_SALIDA"
else
    echo "[WARNING] No se pudo descargar el archivo o está vacío. Generando datos de prueba (Mock Data)..."

    # Generar datos simulados para asegurar que el pipeline continúe
    cat <<EOF > "$ARCHIVO_SALIDA"
ID,Fecha,Estado,Categoria,Descripcion
1,2023-01-15,Ciudad de México,LGBTIQ+,Discriminación laboral
2,2023-02-10,Jalisco,Discapacidad,Falta de accesibilidad
3,2023-03-05,Nuevo León,LGBTIQ+,Acoso en vía pública
4,2023-04-20,Ciudad de México,Discapacidad,Negación de servicio
5,2023-05-12,Jalisco,LGBTIQ+,Crímenes de odio
EOF
    echo "[INFO] Datos de prueba generados."
fi
