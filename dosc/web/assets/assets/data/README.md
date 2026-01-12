# Данные для офлайн режима

Эта папка содержит предзагруженные данные пастбищ для работы приложения в офлайн режиме.

## Как добавить данные

### Вариант 1: Экспорт из GeoServer через браузер

1. Откройте GeoServer в браузере:
   ```
   https://pastures.kazniizhik.kz:8443/geoserver/web/wicket/bookmarkable/org.geoserver.web.demo.MapPreviewPage?0
   ```

2. Выберите слой `pasturepol`

3. Используйте WFS GetFeature запрос:
   ```
   https://pastures.kazniizhik.kz:8443/geoserver/kazniizhik/ows?service=WFS&version=1.0.0&request=GetFeature&typeName=kazniizhik:pasturepol&outputFormat=application/json&maxFeatures=10000
   ```

4. Сохраните ответ как `pastures.json` в папку `assets/data/`

### Вариант 2: Использование curl

```bash
curl -k "https://pastures.kazniizhik.kz:8443/geoserver/kazniizhik/ows?service=WFS&version=1.0.0&request=GetFeature&typeName=kazniizhik:pasturepol&outputFormat=application/json&maxFeatures=10000" -o assets/data/pastures.json
```

### Вариант 3: Через приложение

1. Запустите приложение
2. Нажмите кнопку "Загрузить данные"
3. После успешной загрузки данные будут сохранены в БД
4. Экспортируйте данные из БД (можно добавить функцию экспорта)

## Формат файла

Файл `pastures.json` должен быть в формате GeoJSON:

```json
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "geometry": {
        "type": "Polygon",
        "coordinates": [[[lon, lat], [lon, lat], ...]]
      },
      "properties": {
        "id": 1,
        "number": "1",
        "name": "Пастбище 1"
      }
    }
  ]
}
```

## Примечания

- Файл должен называться `pastures.json`
- Максимальный размер файла рекомендуется до 50MB для быстрой загрузки
- При первом запуске приложение автоматически загрузит данные из этого файла в БД
- После загрузки из assets данные будут доступны офлайн

