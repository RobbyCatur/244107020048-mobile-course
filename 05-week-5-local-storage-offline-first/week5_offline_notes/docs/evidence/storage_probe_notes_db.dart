import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'notes_db.g.dart';

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get body => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
}

@DriftDatabase(tables: [Notes])
class NotesDb extends _$NotesDb {
  NotesDb() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  Stream<List<Note>> watchAllNotes() => select(notes).watch();
}
