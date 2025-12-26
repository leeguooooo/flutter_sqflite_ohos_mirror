import 'package:flutter/widgets.dart';
import 'package:sqflite/src/factory_impl.dart';
import 'package:sqflite_common/sqflite.dart' as sqflite_common;
import 'package:sqflite_example_common/main.dart';

Future<void> main() async {
  // Ensure Flutter binding is initialized first
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ensure sqflite plugin is initialized
  // Set the databaseFactory explicitly in sqflite_common
  sqflite_common.databaseFactoryOrNull ??= sqfliteDatabaseFactoryDefault;
  
  supportsCompatMode = true;
  mainExampleApp();
}
