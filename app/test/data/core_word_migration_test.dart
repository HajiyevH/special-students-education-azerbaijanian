import 'dart:io';
import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class Version4Database extends AppDatabase {
  Version4Database(super.executor) : super.forTesting();
  @override
  int get schemaVersion => 4;
}

void main() {
  test(
    'legacy NOT NULL category migration preserves cards and permits core words',
    () async {
      final dir = await Directory.systemTemp.createTemp('sesim_migration_');
      final file = File('${dir.path}/app.sqlite');
      final old = Version4Database(NativeDatabase(file));
      final now = DateTime(2026, 1, 1);
      await old.categoryDao.insertCategory(
        domain.Category(
          id: 'food',
          nameAz: 'Yemək',
          sortOrder: 0,
          isHidden: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final schema = await old
          .customSelect("SELECT sql FROM sqlite_master WHERE name = 'cards'")
          .getSingle();
      final sql = schema.read<String>('sql');
      expect(sql, contains('"category_id" TEXT NULL'));
      await old.customStatement('ALTER TABLE cards RENAME TO old_cards');
      await old.customStatement(
        sql.replaceFirst(
          '"category_id" TEXT NULL',
          '"category_id" TEXT NOT NULL',
        ),
      );
      await old.customStatement('DROP TABLE old_cards');
      await old.cardDao.insertCard(
        AacCard(
          id: 'apple',
          categoryId: 'food',
          labelAz: 'Alma',
          isHidden: false,
          sortOrder: 0,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await old.close();
      final upgraded = AppDatabase.forTesting(NativeDatabase(file));
      try {
        expect((await upgraded.cardDao.getById('apple'))!.labelAz, 'Alma');
        await upgraded.cardDao.insertCard(
          AacCard(
            id: 'core',
            labelAz: 'Ver',
            isCore: true,
            isHidden: false,
            sortOrder: 0,
            createdAt: now,
            updatedAt: now,
          ),
        );
        expect((await upgraded.cardDao.getById('core'))!.categoryId, isNull);
      } finally {
        await upgraded.close();
        await dir.delete(recursive: true);
      }
    },
  );
}
