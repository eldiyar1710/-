class AppConstants {
  static const String geoserverBaseUrl = 'https://pastures.kazniizhik.kz:8443/geoserver';
  static const String workspace = 'kazniizhik';
  static const String pastureLayer = 'pasturepol';
  static const String burdenLayer = 'burden_pasture';
  
  static const String databaseName = 'pastures.db';
  static const int databaseVersion = 3; // Миграция для поддержки MultiPolygon и пересоздания таблицы
}
