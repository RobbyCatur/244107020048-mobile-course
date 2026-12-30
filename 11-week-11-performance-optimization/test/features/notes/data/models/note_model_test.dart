import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/features/notes/data/models/note_model.dart';

void main() {
  test('fromMap aman terhadap field yang hilang', () {
    final model = NoteModel.fromMap({'title': 'Belanja'});
    expect(model.title, 'Belanja');
    expect(model.id, isNull);
    expect(model.body, '');
    expect(model.dirty, isFalse);
  });

  test('fromMap tidak crash saat updated_at tidak valid', () {
    final model = NoteModel.fromMap({
      'title': 'X',
      'updated_at': 'bukan-tanggal',
    });
    expect(model.updatedAt, DateTime.fromMillisecondsSinceEpoch(0));
  });

  test('flag dirty bertahan pada serialisasi', () {
    final model = NoteModel(
      title: 'a',
      updatedAt: DateTime(2026, 9, 18),
      dirty: true,
    );
    final restored = NoteModel.fromMap(model.toMap());
    expect(restored.dirty, isTrue);
    expect(restored.updatedAt, model.updatedAt);
  });

  test('toEntity menghasilkan entity tanpa mapping SQLite', () {
    final model = NoteModel(
      id: 7,
      title: 'a',
      body: 'b',
      updatedAt: DateTime(2026, 9, 18),
    );
    final entity = model.toEntity();
    expect(entity.id, 7);
    expect(entity.title, 'a');
    expect(entity.body, 'b');
    expect(entity.updatedAt, model.updatedAt);
    expect(model.toMap()['dirty'], 0);
  });
}
