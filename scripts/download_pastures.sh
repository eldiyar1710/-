#!/bin/bash

# Скрипт для загрузки данных пастбищ из GeoServer в assets

GEO_SERVER_URL="https://pastures.kazniizhik.kz:8443/geoserver"
WORKSPACE="kazniizhik"
LAYER="pasturepol"
OUTPUT_FILE="assets/data/pastures.json"

echo "Загрузка данных пастбищ из GeoServer..."
echo "URL: $GEO_SERVER_URL"
echo "Слой: $LAYER"

# Создаем папку если её нет
mkdir -p assets/data

# Загружаем данные
curl -k "${GEO_SERVER_URL}/${WORKSPACE}/ows?service=WFS&version=1.0.0&request=GetFeature&typeName=${WORKSPACE}:${LAYER}&outputFormat=application/json&maxFeatures=10000" \
  -o "$OUTPUT_FILE"

if [ $? -eq 0 ]; then
    echo "✓ Данные успешно загружены в $OUTPUT_FILE"
    
    # Проверяем размер файла
    FILE_SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
    echo "Размер файла: $FILE_SIZE"
    
    # Проверяем формат JSON
    if command -v python3 &> /dev/null; then
        python3 -m json.tool "$OUTPUT_FILE" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "✓ JSON формат валиден"
        else
            echo "⚠ Внимание: JSON формат может быть некорректным"
        fi
    fi
else
    echo "✗ Ошибка при загрузке данных"
    exit 1
fi

