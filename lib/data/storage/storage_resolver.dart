import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'local_storage_impl.dart';
import 'sqlite_storage_impl.dart';
import 'base_storage_service.dart';

StorageService createStorageService() {
  final storageType =
      dotenv.env['STORAGE_TYPE']?.toLowerCase().trim() ?? 'sqflite';

  if (storageType == 'localstorage' || kIsWeb) {
    return LocalStorageService();
  }
  return SqfliteStorageService();
}

