import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'hive_service.dart';
import '../notifications/notification_service.dart';

final hiveServiceProvider = Provider<HiveService>((ref) {
  // Overridden in main.dart
  throw UnimplementedError();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  // Overridden in main.dart
  throw UnimplementedError();
});
