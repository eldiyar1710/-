# Карта пастбищ Казахстана

Flutter приложение для отображения карты пастбищ Казахстана с поддержкой офлайн режима. Приложение построено на Clean Architecture и имеет современный UI/UX в стиле 2ГИС.

## Архитектура

Приложение использует **Clean Architecture** с разделением на три основных слоя:

### 📁 Domain (Доменный слой)
- **Entities** - бизнес-сущности (`Pasture`)
- **Repositories** - интерфейсы репозиториев
- **Use Cases** - бизнес-логика приложения
  - `GetPastures` - получение списка пастбищ
  - `DownloadPastureData` - загрузка данных с сервера
  - `CheckOfflineData` - проверка наличия офлайн данных

### 📁 Data (Слой данных)
- **Models** - модели данных (`PastureModel`)
- **Data Sources** - источники данных
  - `GeoServerRemoteDataSource` - загрузка с GeoServer
  - `PastureLocalDataSource` - локальное хранилище
- **Repositories** - реализации репозиториев (`PastureRepositoryImpl`)

### 📁 Presentation (Слой презентации)
- **Providers** - управление состоянием с Riverpod (`MapNotifier`)
- **Pages** - экраны приложения (`MapPage`)
- **Widgets** - переиспользуемые виджеты
- **Theme** - тема приложения в стиле 2ГИС

### 📁 Core (Общие компоненты)
- **Constants** - константы приложения
- **Errors** - обработка ошибок
- **Utils** - утилиты (Result, расширения)
- **DI** - dependency injection (Riverpod)

## Особенности UI/UX

- 🎨 **Современный дизайн** в стиле 2ГИС
- 🗺️ **Интерактивная карта** с полигонами пастбищ
- 🔢 **Нумерация пастбищ** в центре каждого полигона
- 📱 **Адаптивный интерфейс** для разных размеров экранов
- ⚡ **Плавные анимации** и переходы
- 🔄 **Индикаторы загрузки** с shimmer эффектами
- 💬 **Информативные сообщения** об ошибках и статусе

## Источники данных

- **GeoServer**: https://pastures.kazniizhik.kz:8443/geoserver
- **Слои**:
  - `pasturepol` - полигоны пастбищ
  - `burden_pasture` - данные нагрузки на пастбища

## Установка

1. Убедитесь, что у вас установлен Flutter SDK (версия 3.0.0 или выше)

2. Если это новый проект, создайте структуру платформ:
```bash
flutter create .
```

3. Установите зависимости:
```bash
flutter pub get
```

4. Сгенерируйте код для Riverpod:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

5. **Добавьте данные для офлайн режима (опционально):**
   
   Для работы приложения полностью офлайн, добавьте файл с данными:
   
   ```bash
   # Вариант 1: Используя Python скрипт
   python3 scripts/download_pastures.py
   
   # Вариант 2: Используя Bash скрипт
   ./scripts/download_pastures.sh
   
   # Вариант 3: Вручную через браузер
   # Откройте URL и сохраните как assets/data/pastures.json:
   # https://pastures.kazniizhik.kz:8443/geoserver/kazniizhik/ows?service=WFS&version=1.0.0&request=GetFeature&typeName=kazniizhik:pasturepol&outputFormat=application/json&maxFeatures=10000
   ```
   
   Если файл `assets/data/pastures.json` отсутствует, приложение будет работать, но потребует подключения к интернету для первой загрузки данных.

6. Для iOS (если нужно):
```bash
cd ios
pod install
cd ..
```

## Запуск

```bash
flutter run
```

## Структура проекта

```
lib/
├── core/                      # Общие компоненты
│   ├── constants/            # Константы
│   ├── errors/               # Обработка ошибок
│   ├── utils/                # Утилиты
│   └── di/                   # Dependency Injection
│
├── data/                      # Слой данных
│   ├── datasources/          # Источники данных
│   ├── models/               # Модели данных
│   └── repositories/         # Реализации репозиториев
│
├── domain/                    # Доменный слой
│   ├── entities/             # Сущности
│   ├── repositories/         # Интерфейсы репозиториев
│   └── usecases/             # Use cases
│
├── presentation/              # Слой презентации
│   ├── providers/           # Riverpod providers для state management
│   ├── pages/               # Экраны
│   ├── widgets/             # Виджеты
│   └── theme/               # Тема приложения
│
└── main.dart                 # Точка входа
```

## Технологии

- **Flutter** - фреймворк для разработки
- **Clean Architecture** - архитектурный паттерн
- **Riverpod** - управление состоянием и dependency injection
- **flutter_map** - библиотека для отображения карт
- **dio** - HTTP клиент для запросов к GeoServer
- **sqflite** - локальная база данных для кэширования
- **Google Fonts** - красивые шрифты (Inter)
- **Shimmer** - эффекты загрузки

## Функциональность

### Основные возможности:

1. **Отображение карты пастбищ**
   - Интерактивная карта с полигонами пастбищ
   - Номера пастбищ отображаются в центре каждого полигона
   - Зеленая заливка для визуализации границ пастбищ
   - Современный дизайн маркеров с тенями

2. **Офлайн режим**
   - **Предзагруженные данные**: поддержка данных из `assets/data/pastures.json` для работы без интернета с первого запуска
   - Загрузка данных с GeoServer для офлайн использования
   - Кэширование данных на устройстве в SQLite
   - Автоматическое использование кэшированных данных при отсутствии интернета
   - Автоматическая загрузка из assets при первом запуске, если данных нет в БД

3. **Управление данными**
   - Кнопка загрузки в AppBar для получения данных с сервера
   - Кнопка обновления для перезагрузки данных
   - Прогресс-индикаторы во время загрузки
   - Информативные сообщения об ошибках

4. **UI/UX**
   - Современный Material Design 3
   - Плавные анимации и переходы
   - Адаптивный дизайн
   - Информативные карточки статуса
   - Красивые индикаторы загрузки

## Разрешения

Для работы приложения могут потребоваться следующие разрешения:

- **Интернет** - для загрузки данных с GeoServer
- **Хранилище** - для сохранения офлайн данных

### Android

Добавьте в `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

### iOS

Добавьте в `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## Разработка

### Добавление новых функций

1. **Новый Use Case**: Создайте в `domain/usecases/` и добавьте provider в `core/di/injection_container.dart`
2. **Новый Data Source**: Создайте в `data/datasources/` и добавьте provider
3. **Новый Widget**: Создайте в `presentation/widgets/`
4. **Новый Provider**: Добавьте в `presentation/providers/` или `core/di/injection_container.dart`
5. После изменений в DI запустите: `flutter pub run build_runner build --delete-conflicting-outputs`

### Изменение темы

Отредактируйте `lib/presentation/theme/app_theme.dart` для изменения цветов, шрифтов и стилей.

## Лицензия

Это тестовое приложение для демонстрации интеграции карт пастбищ Казахстана с использованием Clean Architecture.
