import 'package:intl/intl.dart';

class AppHelpers {
  static final _currencyFormatterNoDecimals = NumberFormat.currency(
    locale: 'ru_RU',
    symbol: '₽',
    decimalDigits: 0,
  );

  static final _currencyFormatterWithDecimals = NumberFormat.currency(
    locale: 'ru_RU',
    symbol: '₽',
    decimalDigits: 2,
  );

  static String formatCurrency(double amount) {
    final hasDecimal = (amount * 100).round() % 100 != 0;
    if (hasDecimal) {
      return _currencyFormatterWithDecimals.format(amount).replaceAll('RUB', '₽');
    } else {
      return _currencyFormatterNoDecimals.format(amount).replaceAll('RUB', '₽');
    }
  }

  static String formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'ru_RU').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('dd.MM.yy').format(date);
  }

  static String formatWeekday(DateTime date) {
    final day = DateFormat('EEEE', 'ru_RU').format(date);
    return day[0].toUpperCase() + day.substring(1);
  }

  static String generateReminderMessage({
    required String template,
    required String clientName,
    required DateTime dateTime,
  }) {
    final dateStr = DateFormat('dd.MM (EEEE)', 'ru_RU').format(dateTime);
    final timeStr = formatTime(dateTime);

    return template
        .replaceAll('{name}', clientName)
        .replaceAll('{date}', dateStr)
        .replaceAll('{time}', timeStr);
  }
}
