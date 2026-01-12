# Скрипты для работы с данными

## download_pastures.sh / download_pastures.py

Скрипты для загрузки данных пастбищ из GeoServer в `assets/data/pastures.json`.

### Использование

**Bash скрипт:**
```bash
./scripts/download_pastures.sh
```

**Python скрипт:**
```bash
python3 scripts/download_pastures.py
```

### Что делают скрипты

1. Подключаются к GeoServer
2. Загружают данные слоя `pasturepol` в формате GeoJSON
3. Сохраняют данные в `assets/data/pastures.json`
4. Проверяют валидность JSON
5. Показывают статистику (количество features, размер файла)

### Требования

- Для bash скрипта: `curl`
- Для Python скрипта: Python 3.x (стандартная библиотека)

### Примечания

- Скрипты игнорируют проблемы с SSL сертификатами (флаг `-k` для curl, `ssl.CERT_NONE` для Python)
- Максимальное количество features: 10000
- После загрузки файл будет автоматически использован приложением при первом запуске

