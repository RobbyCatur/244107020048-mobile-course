import 'package:sqflite/sqflite.dart';

import '../../../../app/database/app_database.dart';
import '../../../../core/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({Future<Database> Function()? openDb})
    : _openDb = openDb ?? openAppDatabase;

  final Future<Database> Function() _openDb;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', orderBy: 'updated_at DESC');
      return (
        notes: rows.map((row) => NoteModel.fromMap(row).toEntity()).toList(),
        failure: null,
      );
    } catch (_) {
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca catatan. Coba lagi.'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    try {
      final db = await _openDb();
      final now = DateTime.now();
      final note = NoteModel(
        title: title,
        body: body,
        updatedAt: now,
        dirty: true,
      );
      final id = await db.insert('notes', note.toMap());
      return (note: note.withId(id).toEntity(), failure: null);
    } catch (_) {
      return (
        note: null,
        failure: LocalFailure('Gagal menyimpan catatan. Coba lagi.'),
      );
    }
  }

  @override
  Future<({Failure? failure})> deleteNote(int id) async {
    try {
      final db = await _openDb();
      await db.delete('notes', where: 'id = ?', whereArgs: [id]);
      return (failure: null);
    } catch (_) {
      return (failure: LocalFailure('Gagal menghapus catatan. Coba lagi.'));
    }
  }

  @override
  Future<({int count, Failure? failure})> countDirty() async {
    try {
      final db = await _openDb();
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1',
      );
      return (count: (rows.first['c'] as num?)?.toInt() ?? 0, failure: null);
    } catch (_) {
      return (
        count: 0,
        failure: LocalFailure('Gagal memeriksa catatan. Coba lagi.'),
      );
    }
  }

  @override
  Future<({Failure? failure})> markAllSynced() async {
    try {
      final db = await _openDb();
      await db.update('notes', {'dirty': 0}, where: 'dirty = 1');
      return (failure: null);
    } catch (_) {
      return (
        failure: LocalFailure('Gagal menandai catatan tersinkron. Coba lagi.'),
      );
    }
  }
}
