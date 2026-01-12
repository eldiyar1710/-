# Инструкция по настройке

## Шаги для запуска проекта

1. **Установите зависимости:**
```bash
flutter pub get
```

2. **Сгенерируйте код для Riverpod:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Этот шаг необходим, так как мы используем `riverpod_annotation` для генерации providers. Команда создаст файл `lib/core/di/injection_container.g.dart`.

3. **Запустите приложение:**
```bash
flutter run
```

## При изменении DI

Если вы изменили providers в `lib/core/di/injection_container.dart`, запустите генерацию снова:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Или для автоматической регенерации при изменениях:

```bash
flutter pub run build_runner watch
```

## Структура Riverpod

- **Providers** определены в `lib/core/di/injection_container.dart` с аннотацией `@riverpod`
- **StateNotifier** для управления состоянием карты в `lib/presentation/providers/map_providers.dart`
- **ConsumerWidget/ConsumerStatefulWidget** используются в UI для доступа к providers

