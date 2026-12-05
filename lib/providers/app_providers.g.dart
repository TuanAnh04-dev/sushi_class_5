// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(databaseHelper)
final databaseHelperProvider = DatabaseHelperProvider._();

final class DatabaseHelperProvider
    extends $FunctionalProvider<DatabaseHelper, DatabaseHelper, DatabaseHelper>
    with $Provider<DatabaseHelper> {
  DatabaseHelperProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'databaseHelperProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$databaseHelperHash();

  @$internal
  @override
  $ProviderElement<DatabaseHelper> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DatabaseHelper create(Ref ref) {
    return databaseHelper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatabaseHelper value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatabaseHelper>(value),
    );
  }
}

String _$databaseHelperHash() => r'e26053787ce9be96d68a519f9e77eb6aa4494347';

@ProviderFor(questionBankService)
final questionBankServiceProvider = QuestionBankServiceProvider._();

final class QuestionBankServiceProvider extends $FunctionalProvider<
    MultiSubjectBankService,
    MultiSubjectBankService,
    MultiSubjectBankService> with $Provider<MultiSubjectBankService> {
  QuestionBankServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'questionBankServiceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$questionBankServiceHash();

  @$internal
  @override
  $ProviderElement<MultiSubjectBankService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MultiSubjectBankService create(Ref ref) {
    return questionBankService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MultiSubjectBankService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MultiSubjectBankService>(value),
    );
  }
}

String _$questionBankServiceHash() =>
    r'81d354bdb62ae0092ec65e417304e257e6238e68';

@ProviderFor(ParentEmailNotifier)
final parentEmailProvider = ParentEmailNotifierProvider._();

final class ParentEmailNotifierProvider
    extends $AsyncNotifierProvider<ParentEmailNotifier, String> {
  ParentEmailNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'parentEmailProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$parentEmailNotifierHash();

  @$internal
  @override
  ParentEmailNotifier create() => ParentEmailNotifier();
}

String _$parentEmailNotifierHash() =>
    r'f3d9349da6fde61cdf87d138c649cca83ffb1e16';

abstract class _$ParentEmailNotifier extends $AsyncNotifier<String> {
  FutureOr<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String>, String>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<String>, String>,
        AsyncValue<String>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(subjectSummaries)
final subjectSummariesProvider = SubjectSummariesProvider._();

final class SubjectSummariesProvider extends $FunctionalProvider<
        AsyncValue<Map<String, SubjectDashboardSummary>>,
        Map<String, SubjectDashboardSummary>,
        FutureOr<Map<String, SubjectDashboardSummary>>>
    with
        $FutureModifier<Map<String, SubjectDashboardSummary>>,
        $FutureProvider<Map<String, SubjectDashboardSummary>> {
  SubjectSummariesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'subjectSummariesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$subjectSummariesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, SubjectDashboardSummary>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, SubjectDashboardSummary>> create(Ref ref) {
    return subjectSummaries(ref);
  }
}

String _$subjectSummariesHash() => r'61916c60b51075fce87d8304c551a69fbf15a489';

@ProviderFor(lessonAnalytics)
final lessonAnalyticsProvider = LessonAnalyticsFamily._();

final class LessonAnalyticsProvider extends $FunctionalProvider<
        AsyncValue<List<LessonStatItem>>,
        List<LessonStatItem>,
        FutureOr<List<LessonStatItem>>>
    with
        $FutureModifier<List<LessonStatItem>>,
        $FutureProvider<List<LessonStatItem>> {
  LessonAnalyticsProvider._(
      {required LessonAnalyticsFamily super.from,
      required String? super.argument})
      : super(
          retry: null,
          name: r'lessonAnalyticsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lessonAnalyticsHash();

  @override
  String toString() {
    return r'lessonAnalyticsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<LessonStatItem>> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<LessonStatItem>> create(Ref ref) {
    final argument = this.argument as String?;
    return lessonAnalytics(
      ref,
      subjectCode: argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LessonAnalyticsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lessonAnalyticsHash() => r'6f6e1f0f6a467fa547a87f18c19e44f8753ea0fc';

final class LessonAnalyticsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<LessonStatItem>>, String?> {
  LessonAnalyticsFamily._()
      : super(
          retry: null,
          name: r'lessonAnalyticsProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  LessonAnalyticsProvider call({
    String? subjectCode,
  }) =>
      LessonAnalyticsProvider._(argument: subjectCode, from: this);

  @override
  String toString() => r'lessonAnalyticsProvider';
}

@ProviderFor(SavedExamsNotifier)
final savedExamsProvider = SavedExamsNotifierProvider._();

final class SavedExamsNotifierProvider
    extends $AsyncNotifierProvider<SavedExamsNotifier, List<SavedExamModel>> {
  SavedExamsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'savedExamsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$savedExamsNotifierHash();

  @$internal
  @override
  SavedExamsNotifier create() => SavedExamsNotifier();
}

String _$savedExamsNotifierHash() =>
    r'abd88dcc7744ddf8022c70bef7bccfe290d6c0fe';

abstract class _$SavedExamsNotifier
    extends $AsyncNotifier<List<SavedExamModel>> {
  FutureOr<List<SavedExamModel>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncValue<List<SavedExamModel>>, List<SavedExamModel>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<List<SavedExamModel>>, List<SavedExamModel>>,
        AsyncValue<List<SavedExamModel>>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ExamHistoryNotifier)
final examHistoryProvider = ExamHistoryNotifierProvider._();

final class ExamHistoryNotifierProvider extends $AsyncNotifierProvider<
    ExamHistoryNotifier, List<ExamResultRecord>> {
  ExamHistoryNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'examHistoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$examHistoryNotifierHash();

  @$internal
  @override
  ExamHistoryNotifier create() => ExamHistoryNotifier();
}

String _$examHistoryNotifierHash() =>
    r'f2c76348199680741df0cb6468e45962292d873e';

abstract class _$ExamHistoryNotifier
    extends $AsyncNotifier<List<ExamResultRecord>> {
  FutureOr<List<ExamResultRecord>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncValue<List<ExamResultRecord>>, List<ExamResultRecord>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<List<ExamResultRecord>>, List<ExamResultRecord>>,
        AsyncValue<List<ExamResultRecord>>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveExamNotifier)
final activeExamProvider = ActiveExamNotifierProvider._();

final class ActiveExamNotifierProvider
    extends $NotifierProvider<ActiveExamNotifier, ActiveExamState?> {
  ActiveExamNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeExamProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeExamNotifierHash();

  @$internal
  @override
  ActiveExamNotifier create() => ActiveExamNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActiveExamState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActiveExamState?>(value),
    );
  }
}

String _$activeExamNotifierHash() =>
    r'0f648a6b4efb6a420861468f31d894f2bba41d03';

abstract class _$ActiveExamNotifier extends $Notifier<ActiveExamState?> {
  ActiveExamState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ActiveExamState?, ActiveExamState?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ActiveExamState?, ActiveExamState?>,
        ActiveExamState?,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
