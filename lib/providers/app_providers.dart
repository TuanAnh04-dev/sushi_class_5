import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../core/database/database_helper.dart';
import '../models/exam_models.dart';
import '../models/question_model.dart';
import '../services/multi_subject_bank_service.dart';

part 'app_providers.g.dart';

@riverpod
DatabaseHelper databaseHelper(Ref ref) {
  return DatabaseHelper.instance;
}

@riverpod
MultiSubjectBankService questionBankService(Ref ref) {
  return MultiSubjectBankService();
}

// ================= CÀI ĐẶT EMAIL PHỤ HUYNH =================

@riverpod
class ParentEmailNotifier extends _$ParentEmailNotifier {
  @override
  Future<String> build() async {
    return ref.read(databaseHelperProvider).getSetting('parent_email', defaultValue: '');
  }

  Future<void> saveEmail(String email) async {
    await ref.read(databaseHelperProvider).setSetting('parent_email', email.trim());
    ref.invalidateSelf();
  }
}

// ================= DASHBOARD SUMMARY & ANALYTICS =================

@riverpod
Future<Map<String, SubjectDashboardSummary>> subjectSummaries(Ref ref) async {
  return ref.read(databaseHelperProvider).getSubjectSummaries();
}

@riverpod
Future<List<LessonStatItem>> lessonAnalytics(Ref ref, {String? subjectCode}) async {
  return ref.read(databaseHelperProvider).getLessonAnalytics(subjectCode: subjectCode);
}

// ================= KHO ĐỀ ĐÃ NẠP (PDF / JSON) =================

@riverpod
class SavedExamsNotifier extends _$SavedExamsNotifier {
  @override
  Future<List<SavedExamModel>> build() async {
    return ref.read(databaseHelperProvider).getAllSavedExams();
  }

  Future<void> addSavedExam(SavedExamModel exam) async {
    await ref.read(databaseHelperProvider).insertSavedExam(exam);
    ref.invalidateSelf();
  }

  Future<void> deleteSavedExam(String id) async {
    await ref.read(databaseHelperProvider).deleteSavedExam(id);
    ref.invalidateSelf();
  }
}

// ================= LỊCH SỬ BÀI LÀM =================

@riverpod
class ExamHistoryNotifier extends _$ExamHistoryNotifier {
  @override
  Future<List<ExamResultRecord>> build() async {
    return ref.read(databaseHelperProvider).getAllExamResults();
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(databaseHelperProvider).deleteExamResult(id);
    ref.invalidateSelf();
    ref.invalidate(lessonAnalyticsProvider);
    ref.invalidate(subjectSummariesProvider);
  }
}

// ================= PHIÊN LÀM BÀI THI HIỆN TẠI =================

class ActiveExamState {
  final ExamConfig config;
  final List<QuestionModel> questions;
  final Map<int, String> userAnswers;
  final Set<int> flaggedIndices;
  final int currentIndex;
  final int elapsedSeconds;
  final bool isSubmitted;
  final ExamResultRecord? resultRecord;

  const ActiveExamState({
    required this.config,
    required this.questions,
    this.userAnswers = const {},
    this.flaggedIndices = const {},
    this.currentIndex = 0,
    this.elapsedSeconds = 0,
    this.isSubmitted = false,
    this.resultRecord,
  });

  ActiveExamState copyWith({
    ExamConfig? config,
    List<QuestionModel>? questions,
    Map<int, String>? userAnswers,
    Set<int>? flaggedIndices,
    int? currentIndex,
    int? elapsedSeconds,
    bool? isSubmitted,
    ExamResultRecord? resultRecord,
  }) {
    return ActiveExamState(
      config: config ?? this.config,
      questions: questions ?? this.questions,
      userAnswers: userAnswers ?? this.userAnswers,
      flaggedIndices: flaggedIndices ?? this.flaggedIndices,
      currentIndex: currentIndex ?? this.currentIndex,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      resultRecord: resultRecord ?? this.resultRecord,
    );
  }
}

@Riverpod(keepAlive: true)
class ActiveExamNotifier extends _$ActiveExamNotifier {
  @override
  ActiveExamState? build() {
    return null;
  }

  Future<void> startGeneratedExam(ExamConfig config) async {
    final bank = ref.read(questionBankServiceProvider);
    final savedExams = await ref
        .read(databaseHelperProvider)
        .getAllSavedExams(subjectCode: config.subjectCode);

    final questions = bank.generateExamQuestions(
      subjectCode: config.subjectCode,
      selectedLessonIds: config.selectedLessonIds,
      count: config.questionCount,
      difficulty: config.difficulty,
      savedExamsForSubject: savedExams,
    );

    state = ActiveExamState(
      config: config,
      questions: questions,
    );
  }

  void startCustomQuestionList({
    required String subjectCode,
    required String title,
    required List<QuestionModel> questions,
    TimerMode timerMode = TimerMode.noTimer,
    int timeLimitMinutes = 30,
  }) {
    state = ActiveExamState(
      config: ExamConfig(
        subjectCode: subjectCode,
        title: title,
        questionCount: questions.length,
        timerMode: timerMode,
        timeLimitMinutes: timeLimitMinutes,
      ),
      questions: questions,
    );
  }

  void selectQuestion(int index) {
    if (state == null || index < 0 || index >= state!.questions.length) return;
    state = state!.copyWith(currentIndex: index);
  }

  void updateAnswer(int index, String answer) {
    if (state == null || state!.isSubmitted) return;
    final updated = Map<int, String>.from(state!.userAnswers);
    if (answer.trim().isEmpty) {
      updated.remove(index);
    } else {
      updated[index] = answer;
    }
    state = state!.copyWith(userAnswers: updated);
  }

  void toggleFlag(int index) {
    if (state == null || state!.isSubmitted) return;
    final updated = Set<int>.from(state!.flaggedIndices);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    state = state!.copyWith(flaggedIndices: updated);
  }

  void tickSecond() {
    if (state == null || state!.isSubmitted) return;
    if (state!.config.timerMode == TimerMode.noTimer) return;

    final nextSec = state!.elapsedSeconds + 1;
    state = state!.copyWith(elapsedSeconds: nextSec);

    if (state!.config.timerMode == TimerMode.countDown) {
      final maxSec = state!.config.timeLimitMinutes * 60;
      if (nextSec >= maxSec) {
        submitExam();
      }
    }
  }

  Future<ExamResultRecord?> submitExam() async {
    final current = state;
    if (current == null || current.isSubmitted) return current?.resultRecord;

    int correct = 0;
    final List<QuestionAttemptDetail> details = [];

    for (int i = 0; i < current.questions.length; i++) {
      final q = current.questions[i];
      final ans = current.userAnswers[i] ?? '';
      final isOk = q.checkAnswer(ans);
      if (isOk) correct++;

      details.add(QuestionAttemptDetail(
        question: q,
        userAnswer: ans,
        isCorrect: isOk,
      ));
    }

    final total = current.questions.length;
    final rawScore = total == 0 ? 0.0 : (correct / total) * 10.0;
    final roundedScore = double.parse(rawScore.toStringAsFixed(2));

    final record = ExamResultRecord(
      id: const Uuid().v4(),
      subjectCode: current.config.subjectCode,
      examTitle: current.config.title,
      completedAt: DateTime.now(),
      score: roundedScore,
      correctCount: correct,
      totalCount: total,
      durationSeconds: current.config.timerMode == TimerMode.noTimer
          ? null
          : current.elapsedSeconds,
      details: details,
    );

    await ref.read(databaseHelperProvider).saveExamResult(record);
    ref.invalidate(examHistoryProvider);
    ref.invalidate(lessonAnalyticsProvider);
    ref.invalidate(subjectSummariesProvider);

    state = current.copyWith(
      isSubmitted: true,
      resultRecord: record,
    );

    return record;
  }
}
