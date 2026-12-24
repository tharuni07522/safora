import 'package:flutter/material.dart';

import 'app.dart';
import 'services/safora_storage.dart';
import 'state/safora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SaforaStorage storage;
  try {
    storage = await SharedPreferencesStorage.create();
  } catch (_) {
    // Graceful fallback if local preferences cannot initialize.
    storage = InMemorySaforaStorage();
  }

  final controller = SaforaController(storage: storage);
  await controller.load();

  runApp(SaforaApp(controller: controller));
}
