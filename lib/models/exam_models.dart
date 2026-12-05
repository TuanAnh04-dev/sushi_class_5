import 'dart:convert';
import 'question_model.dart';

enum TimerMode {
  noTimer,    // Không tính giờ
  countUp,    // Tự luyện (Đếm tiến)
  countDown,  // Thi thử (Đếm ngược)
}

enum DifficultyLevel {
  basic,
  advanced,
  mixed,
}

class ExamConfig {
  final String subjectCode;
  final String title;
  final List<String> selectedLessonIds;
  final int questionCount;
  final DifficultyLevel difficulty;
  final TimerMode timerMode;
  final int timeLimitMinutes;

  const ExamConfig({
    required this.subjectCode,
    required this.title,
    this.selectedLessonIds = const [],
    this.questionCount = 10,
    this.difficulty = DifficultyLevel.mixed,
    this.timerMode = TimerMode.noTimer,
    this.timeLimitMinutes = 30,
  });
}

class SavedExamModel {
  final String id;
  final String subjectCode;
  final String lessonId;
  final String title;
  final String sourceType; // 'pdf', 'json', 'custom'
  final DateTime createdAt;
  final List<QuestionModel> questions;

  const SavedExamModel({
    required this.id,
    required this.subjectCode,
    required this.lessonId,
    required this.title,
    required this.sourceType,
    required this.createdAt,
    required this.questions,
  });

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'subject_code': subjectCode,
      'lesson_id': lessonId,
      'title': title,
      'source_type': sourceType,
      'created_at': createdAt.toIso8601String(),
      'questions_json': jsonEncode(questions.map((q) => q.toJson()).toList()),
    };
  }

  factory SavedExamModel.fromDbMap(Map<String, dynamic> map) {
    final List<dynamic> decoded = jsonDecode(map['questions_json'] as String);
    return SavedExamModel(
      id: map['id'] as String,
      subjectCode: (map['subject_code'] ?? 'toan') as String,
      lessonId: (map['lesson_id'] ?? 'general') as String,
      title: map['title'] as String,
      sourceType: map['source_type'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      questions: decoded
          .map((item) => QuestionModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class QuestionAttemptDetail {
  final QuestionModel question;
  final String userAnswer;
  final bool isCorrect;

  const QuestionAttemptDetail({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  Map<String, dynamic> toJson() {
    return {
      'question': question.toJson(),
      'user_answer': userAnswer,
      'is_correct': isCorrect,
    };
  }

  factory QuestionAttemptDetail.fromJson(Map<String, dynamic> json) {
    return QuestionAttemptDetail(
      question: QuestionModel.fromJson(json['question'] as Map<String, dynamic>),
      userAnswer: (json['user_answer'] ?? '').toString(),
      isCorrect: json['is_correct'] == true,
    );
  }
}

class ExamResultRecord {
  final String id;
  final String subjectCode;
  final String examTitle;
  final DateTime completedAt;
  final double score;
  final int correctCount;
  final int totalCount;
  final int? durationSeconds;
  final List<QuestionAttemptDetail> details;

  const ExamResultRecord({
    required this.id,
    required this.subjectCode,
    required this.examTitle,
    required this.completedAt,
    required this.score,
    required this.correctCount,
    required this.totalCount,
    this.durationSeconds,
    required this.details,
  });

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'subject_code': subjectCode,
      'exam_title': examTitle,
      'completed_at': completedAt.toIso8601String(),
      'score': score,
      'correct_count': correctCount,
      'total_count': totalCount,
      'duration_seconds': durationSeconds,
      'details_json': jsonEncode(details.map((d) => d.toJson()).toList()),
    };
  }

  factory ExamResultRecord.fromDbMap(Map<String, dynamic> map) {
    final List<dynamic> decoded = jsonDecode(map['details_json'] as String);
    return ExamResultRecord(
      id: map['id'] as String,
      subjectCode: (map['subject_code'] ?? 'toan') as String,
      examTitle: map['exam_title'] as String,
      completedAt: DateTime.parse(map['completed_at'] as String),
      score: (map['score'] as num).toDouble(),
      correctCount: map['correct_count'] as int,
      totalCount: map['total_count'] as int,
      durationSeconds: map['duration_seconds'] as int?,
      details: decoded
          .map((item) => QuestionAttemptDetail.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LessonStatItem {
  final String subjectCode;
  final String lessonId;
  final int totalAttempts;
  final int correctCount;

  const LessonStatItem({
    required this.subjectCode,
    required this.lessonId,
    required this.totalAttempts,
    required this.correctCount,
  });

  int get wrongCount => totalAttempts - correctCount;
  double get accuracyRate =>
      totalAttempts == 0 ? 0.0 : (correctCount / totalAttempts) * 100.0;
}

class SubjectDashboardSummary {
  final String subjectCode;
  final int examsTaken;
  final double averageScore;
  final int maxLessonReached;

  const SubjectDashboardSummary({
    required this.subjectCode,
    required this.examsTaken,
    required this.averageScore,
    required this.maxLessonReached,
  });
}
