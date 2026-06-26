import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nail_base/core/utils/helpers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru_RU', null);
  });

  group('AppHelpers tests', () {
    test('formatCurrency converts double correctly to Rubles format', () {
      final result1 = AppHelpers.formatCurrency(1500.0);
      expect(result1.contains('1'), true);
      expect(result1.contains('500'), true);
      expect(result1.contains('₽'), true);
      expect(result1.contains(','), false);

      final result2 = AppHelpers.formatCurrency(1500.50);
      expect(result2.contains('1'), true);
      expect(result2.contains('500'), true);
      expect(result2.contains('50'), true);
      expect(result2.contains('₽'), true);
      expect(result2.contains(','), true);
    });

    test('generateReminderMessage replaces placeholders correctly', () {
      const template = 'Привет, {name}! Запись {date} в {time}.';
      final dateTime = DateTime(2026, 6, 25, 14, 30);
      final result = AppHelpers.generateReminderMessage(
        template: template,
        clientName: 'Анна',
        dateTime: dateTime,
      );

      expect(result.contains('Анна'), true);
      expect(result.contains('14:30'), true);
    });
  });
}
