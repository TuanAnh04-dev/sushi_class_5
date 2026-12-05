import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/exam_models.dart';
import '../../models/question_model.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lop5_ctst_damon_v2.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE saved_exams (
        id TEXT PRIMARY KEY,
        subject_code TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        title TEXT NOT NULL,
        source_type TEXT NOT NULL,
        created_at TEXT NOT NULL,
        questions_json TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exam_results (
        id TEXT PRIMARY KEY,
        subject_code TEXT NOT NULL,
        exam_title TEXT NOT NULL,
        completed_at TEXT NOT NULL,
        score REAL NOT NULL,
        correct_count INTEGER NOT NULL,
        total_count INTEGER NOT NULL,
        duration_seconds INTEGER,
        details_json TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE question_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        result_id TEXT NOT NULL,
        subject_code TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        is_correct INTEGER NOT NULL,
        attempted_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        setting_key TEXT PRIMARY KEY,
        setting_value TEXT NOT NULL
      )
    ''');
  }

  // ================= SETTINGS (EMAIL PHỤ HUYNH & TIẾN ĐỘ BÀI HỌC) =================

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'setting_key': key, 'setting_value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> getSetting(String key, {String defaultValue = ''}) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      where: 'setting_key = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return defaultValue;
    return rows.first['setting_value'] as String;
  }

  // ================= SAVED EXAMS (PDF / JSON) =================

  Future<void> insertSavedExam(SavedExamModel exam) async {
    final db = await database;
    await db.insert(
      'saved_exams',
      exam.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SavedExamModel>> getAllSavedExams({String? subjectCode}) async {
    final db = await database;
    final maps = subjectCode == null
        ? await db.query('saved_exams', orderBy: 'created_at DESC')
        : await db.query(
            'saved_exams',
            where: 'subject_code = ?',
            whereArgs: [subjectCode],
            orderBy: 'created_at DESC',
          );
    return maps.map((m) => SavedExamModel.fromDbMap(m)).toList();
  }

  Future<void> deleteSavedExam(String id) async {
    final db = await database;
    await db.delete('saved_exams', where: 'id = ?', whereArgs: [id]);
  }

  // ================= EXAM RESULTS & ANALYTICS =================

  Future<void> saveExamResult(ExamResultRecord record) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'exam_results',
        record.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final detail in record.details) {
        await txn.insert('question_attempts', {
          'result_id': record.id,
          'subject_code': detail.question.subjectCode,
          'lesson_id': detail.question.lessonId,
          'is_correct': detail.isCorrect ? 1 : 0,
          'attempted_at': record.completedAt.toIso8601String(),
        });
      }
    });
  }

  Future<List<ExamResultRecord>> getAllExamResults({String? subjectCode}) async {
    final db = await database;
    final maps = subjectCode == null
        ? await db.query('exam_results', orderBy: 'completed_at DESC')
        : await db.query(
            'exam_results',
            where: 'subject_code = ?',
            whereArgs: [subjectCode],
            orderBy: 'completed_at DESC',
          );
    return maps.map((m) => ExamResultRecord.fromDbMap(m)).toList();
  }

  Future<void> deleteExamResult(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('exam_results', where: 'id = ?', whereArgs: [id]);
      await txn.delete('question_attempts', where: 'result_id = ?', whereArgs: [id]);
    });
  }

  /// Truy vấn tổng hợp theo từng bài học của từng môn, xếp bài hay sai nhất lên đầu
  Future<List<LessonStatItem>> getLessonAnalytics({String? subjectCode}) async {
    final db = await database;
    final rows = subjectCode == null
        ? await db.rawQuery('''
            SELECT subject_code, lesson_id, COUNT(*) as total_attempts, SUM(is_correct) as correct_count
            FROM question_attempts
            GROUP BY subject_code, lesson_id
          ''')
        : await db.rawQuery('''
            SELECT subject_code, lesson_id, COUNT(*) as total_attempts, SUM(is_correct) as correct_count
            FROM question_attempts
            WHERE subject_code = ?
            GROUP BY subject_code, lesson_id
          ''', [subjectCode]);

    final list = rows.map((row) {
      return LessonStatItem(
        subjectCode: row['subject_code'] as String,
        lessonId: row['lesson_id'] as String,
        totalAttempts: (row['total_attempts'] as num).toInt(),
        correctCount: (row['correct_count'] as num).toInt(),
      );
    }).toList();

    list.sort((a, b) => a.accuracyRate.compareTo(b.accuracyRate));
    return list;
  }

  /// Tổng hợp điểm trung bình theo từng môn cho Dashboard
  Future<Map<String, SubjectDashboardSummary>> getSubjectSummaries() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT subject_code, COUNT(*) as exams_taken, AVG(score) as avg_score
      FROM exam_results
      GROUP BY subject_code
    ''');

    final Map<String, SubjectDashboardSummary> map = {};
    for (final r in rows) {
      final code = r['subject_code'] as String;
      final savedMaxStr = await getSetting('max_lesson_$code', defaultValue: '2');
      map[code] = SubjectDashboardSummary(
        subjectCode: code,
        examsTaken: (r['exams_taken'] as num).toInt(),
        averageScore: (r['avg_score'] as num).toDouble(),
        maxLessonReached: int.tryParse(savedMaxStr) ?? 2,
      );
    }
    return map;
  }

  // ================= BACKUP / RESTORE =================

  Future<Map<String, dynamic>> exportFullBackup() async {
    final exams = await getAllSavedExams();
    final results = await getAllExamResults();

    return {
      'app': 'lop5_ontap_damon_app',
      'version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'saved_exams': exams.map((e) => e.toDbMap()).toList(),
      'exam_results': results.map((r) => r.toDbMap()).toList(),
    };
  }
}
