import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class SeedDatabase {
  SeedDatabase();

  static const _assetPath = 'assets/data/marsmatch.sqlite';

  // Use a versioned filename so a future seed schema can be copied alongside
  // the previous one without trying to mutate the read-only packaged database.
  static const _databaseFilename = 'marsmatch_seed_v1.sqlite';

  Future<Database>? _databaseFuture;

  Future<Database> get database async {
    try {
      return await (_databaseFuture ??= _open());
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    final databasePath = p.join(directory, _databaseFilename);
    final databaseFile = File(databasePath);

    if (!await databaseFile.exists()) {
      final asset = await rootBundle.load(_assetPath);
      final bytes = asset.buffer.asUint8List(
        asset.offsetInBytes,
        asset.lengthInBytes,
      );
      await databaseFile.writeAsBytes(bytes, flush: true);
    }

    return openDatabase(databasePath, readOnly: true);
  }
}
