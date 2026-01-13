import 'package:flutter/material.dart';
import 'package:kazakhstan_pastures_map/domain/entities/pasture.dart';
import 'package:kazakhstan_pastures_map/presentation/theme/app_theme.dart';

class PastureDetailsDialog extends StatelessWidget {
  final Pasture pasture;

  const PastureDetailsDialog({
    super.key,
    required this.pasture,
  });

  @override
  Widget build(BuildContext context) {
    final properties = pasture.properties ?? {};
    
    // Форматируем значения для отображения
    String formatValue(dynamic value) {
      if (value == null) return '—';
      if (value is double) {
        // Если очень маленькое число (почти 0), показываем как 0
        if (value.abs() < 0.0001) return '0';
        // Форматируем большие числа
        if (value.abs() >= 1000000) {
          return '${(value / 1000000).toStringAsFixed(2)} млн';
        } else if (value.abs() >= 1000) {
          return '${(value / 1000).toStringAsFixed(2)} тыс';
        }
        return value.toStringAsFixed(2);
      }
      return value.toString();
    }

    // Названия полей на русском
    Map<String, String> fieldNames = {
      'objectid': 'ID объекта',
      'obgect_id': 'ID объекта (альт.)',
      'class_id': 'ID класса',
      'otdely_id': 'ID отделения',
      'subtype_id': 'ID подтипа',
      'group_id': 'ID группы',
      'ur_v': 'Урожайность (весна)',
      'ur_l': 'Урожайность (лето)',
      'ur_o': 'Урожайность (осень)',
      'ur_z': 'Урожайность (зима)',
      'korm_v': 'Корм (весна)',
      'korm_l': 'Корм (лето)',
      'korm_o': 'Корм (осень)',
      'korm_z': 'Корм (зима)',
      'recommend_': 'Рекомендация',
      'recom_catt': 'Рекомендуемый скот',
      'relief_id': 'ID рельефа',
      'zone_id': 'ID зоны',
      'haying_id': 'ID сенокоса',
      'shape_leng': 'Длина периметра (м)',
      'shape_area': 'Площадь (м²)',
      'name': 'Название',
      'number': 'Номер',
      'id': 'ID',
    };

    String getFieldName(String key) {
      return fieldNames[key.toLowerCase()] ?? key;
    }

    // Сортируем свойства: сначала важные, потом остальные
    List<MapEntry<String, dynamic>> sortedProperties = properties.entries.toList()
      ..sort((a, b) {
        final aKey = a.key.toLowerCase();
        final bKey = b.key.toLowerCase();
        
        // Приоритет для важных полей
        final priority = {
          'objectid': 1,
          'obgect_id': 2,
          'name': 3,
          'number': 4,
          'shape_area': 5,
          'shape_leng': 6,
          'class_id': 7,
          'group_id': 8,
        };
        
        final aPriority = priority[aKey] ?? 100;
        final bPriority = priority[bKey] ?? 100;
        
        if (aPriority != bPriority) {
          return aPriority.compareTo(bPriority);
        }
        
        return a.key.compareTo(b.key);
      });

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Заголовок
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.grass,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Пастбище ${pasture.properties?['objectid'] ?? pasture.id}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (pasture.name != null)
                          Text(
                            pasture.name!,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Содержимое
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Основная информация
                    if (sortedProperties.isNotEmpty) ...[
                      const Text(
                        'Все данные из JSON',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...sortedProperties.map((entry) {
                        final key = entry.key;
                        final value = entry.value;
                        final displayName = getFieldName(key);
                        final displayValue = formatValue(value);
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.borderColor,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  displayName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  displayValue,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textSecondary,
                                  ),
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ] else
                      const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            'Нет дополнительных данных',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    
                    // Информация о координатах
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.map,
                                color: AppTheme.primaryColor,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Геометрия',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Полигонов: ${pasture.coordinates.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (pasture.coordinates.isNotEmpty)
                            Text(
                              'Точек в первом полигоне: ${pasture.coordinates[0].length}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Кнопка закрытия
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppTheme.borderColor,
                    width: 1,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Закрыть',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
