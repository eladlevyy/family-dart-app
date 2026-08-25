import 'package:flutter/material.dart';
import 'services/app_database.dart';
import 'services/family_cloud.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.init();
  await FamilyCloud.initialize();
  runApp(const KidsChoresApp());
}