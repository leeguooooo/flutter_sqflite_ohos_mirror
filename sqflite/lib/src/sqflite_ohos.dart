import 'package:sqflite/sqflite.dart';

import 'factory_impl.dart';

/// sqflite OHOS plugin registration.
class SqfliteOhos {
  /// Registers this plugin as the default database factory (if not already set).
  static void registerWith() {
    databaseFactoryOrNull ??= sqfliteDatabaseFactoryDefault;
  }
}
