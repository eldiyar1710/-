#!/usr/bin/env python3
"""
Скрипт для загрузки данных пастбищ из GeoServer в assets/data/pastures.json
"""

import json
import urllib.request
import urllib.error
import ssl
import os
import sys

# Настройки
GEO_SERVER_URL = "https://pastures.kazniizhik.kz:8443/geoserver"
WORKSPACE = "kazniizhik"
LAYER = "pasturepol"
OUTPUT_FILE = "assets/data/pastures.json"
MAX_FEATURES = 10000

def download_pastures():
    """Загружает данные пастбищ из GeoServer"""
    
    # Создаем папку если её нет
    os.makedirs(os.path.dirname(OUTPUT_FILE), exist_ok=True)
    
    # URL для запроса
    url = (
        f"{GEO_SERVER_URL}/{WORKSPACE}/ows"
        f"?service=WFS"
        f"&version=1.0.0"
        f"&request=GetFeature"
        f"&typeName={WORKSPACE}:{LAYER}"
        f"&outputFormat=application/json"
        f"&maxFeatures={MAX_FEATURES}"
    )
    
    print(f"Загрузка данных из GeoServer...")
    print(f"URL: {url}")
    print(f"Слой: {LAYER}")
    
    try:
        # Создаем SSL контекст для игнорирования самоподписанных сертификатов
        ssl_context = ssl.create_default_context()
        ssl_context.check_hostname = False
        ssl_context.verify_mode = ssl.CERT_NONE
        
        # Загружаем данные
        with urllib.request.urlopen(url, context=ssl_context, timeout=60) as response:
            data = response.read()
            
            # Парсим JSON для проверки
            json_data = json.loads(data.decode('utf-8'))
            
            # Сохраняем в файл
            with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
                json.dump(json_data, f, ensure_ascii=False, indent=2)
            
            # Статистика
            features_count = len(json_data.get('features', []))
            file_size = os.path.getsize(OUTPUT_FILE)
            
            print(f"\n✓ Данные успешно загружены!")
            print(f"  Файл: {OUTPUT_FILE}")
            print(f"  Количество features: {features_count}")
            print(f"  Размер файла: {file_size / 1024 / 1024:.2f} MB")
            
            if features_count == 0:
                print("  ⚠ Внимание: файл не содержит features")
            elif features_count >= MAX_FEATURES:
                print(f"  ⚠ Внимание: достигнут лимит {MAX_FEATURES} features")
            
            return True
            
    except urllib.error.URLError as e:
        print(f"\n✗ Ошибка при загрузке данных: {e}")
        return False
    except json.JSONDecodeError as e:
        print(f"\n✗ Ошибка при парсинге JSON: {e}")
        return False
    except Exception as e:
        print(f"\n✗ Неожиданная ошибка: {e}")
        return False

if __name__ == "__main__":
    success = download_pastures()
    sys.exit(0 if success else 1)

