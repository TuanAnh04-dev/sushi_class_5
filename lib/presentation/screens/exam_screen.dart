import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../models/exam_models.dart';
import '../../models/question_model.dart';
import '../../providers/app_providers.dart';
import '../widgets/math_keyboard.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/scratchpad_dialog.dart';
import 'result_screen.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  Timer? _timer;
  late TextEditingController _answerController;
  final FlutterTts _flutterTts = FlutterTts();
  int _lastSyncedIndex = -1;
  bool _isSpeaking = false;

  // Lưu chỉ số các thẻ từ đã bấm chọn cho dạng câu hỏi Sentence Reordering (Tiếng Anh)
  final Map<int, List<int>> _selectedWordIndices = {};

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController();
    _initTts();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final state = ref.read(activeExamProvider);
      if (state == null || state.isSubmitted) return;
      ref.read(activeExamProvider.notifier).tickSecond();

      final updated = ref.read(activeExamProvider);
      if (updated != null && updated.isSubmitted && updated.resultRecord != null && mounted) {
        _navigateToResult(updated.resultRecord!);
      }
    });
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setPitch(1.0);
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  Future<void> _speakAudio(String text, {double rate = 0.48}) async {
    if (text.trim().isEmpty) return;
    await _flutterTts.stop();
    await _flutterTts.setSpeechRate(rate);
    setState(() => _isSpeaking = true);
    await _flutterTts.speak(text);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flutterTts.stop();
    _answerController.dispose();
    super.dispose();
  }

  void _navigateToResult(ExamResultRecord record) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(record: record)),
    );
  }

  String _formatSeconds(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _confirmAndSubmit(ActiveExamState examState) async {
    final unanswered = examState.questions.length - examState.userAnswers.length;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận nộp bài'),
        content: Text(
          unanswered > 0
              ? 'Còn $unanswered câu chưa hoàn thành. Bé có chắc chắn muốn nộp bài và chấm điểm ngay không?'
              : 'Bé đã làm xong tất cả các câu hỏi. Nộp bài để xem điểm và lời giải chi tiết nhé?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Kiểm tra lại'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Nộp bài & Chấm điểm'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final record = await ref.read(activeExamProvider.notifier).submitExam();
      if (record != null && mounted) {
        _navigateToResult(record);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final examState = ref.watch(activeExamProvider);
    if (examState == null) {
      return const Scaffold(body: Center(child: Text('Không tìm thấy dữ liệu bài thi.')));
    }

    final currentIndex = examState.currentIndex;
    final question = examState.questions[currentIndex];
    final subjectInfo = CurriculumCTST.getSubjectByCode(examState.config.subjectCode);

    if (_lastSyncedIndex != currentIndex) {
      _lastSyncedIndex = currentIndex;
      _answerController.text = examState.userAnswers[currentIndex] ?? '';
      _flutterTts.stop();
      _isSpeaking = false;
    }

    Widget? timerWidget;
    if (examState.config.timerMode == TimerMode.countUp) {
      timerWidget = Chip(
        avatar: const Icon(Icons.timer_outlined, size: 18),
        label: Text(_formatSeconds(examState.elapsedSeconds)),
      );
    } else if (examState.config.timerMode == TimerMode.countDown) {
      final remain = (examState.config.timeLimitMinutes * 60 - examState.elapsedSeconds)
          .clamp(0, 99999);
      timerWidget = Chip(
        backgroundColor: remain < 60 ? Colors.red.shade100 : Colors.amber.shade100,
        avatar: const Icon(Icons.hourglass_bottom, size: 18),
        label: Text(
          _formatSeconds(remain),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: subjectInfo.color,
        title: Text(
          examState.config.title,
          style: const TextStyle(fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (timerWidget != null) ...[
            timerWidget,
            const SizedBox(width: 8),
          ],
          if (examState.config.subjectCode == 'toan')
            IconButton(
              tooltip: 'Mở bảng nháp điện tử',
              icon: const Icon(Icons.draw_outlined),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const ScratchpadDialog(),
              ),
            ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => _confirmAndSubmit(examState),
              child: const Text('NỘP BÀI'),
            ),
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobileBody: Column(
          children: [
            _buildHorizontalQuestionStrip(examState),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildQuestionWorkspace(examState, question, subjectInfo),
              ),
            ),
          ],
        ),
        desktopBody: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: SingleChildScrollView(
                  child: _buildQuestionWorkspace(examState, question, subjectInfo),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 3,
                child: _buildSidebarNavigator(examState),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionWorkspace(
    ActiveExamState examState,
    QuestionModel question,
    SubjectInfo subjectInfo,
  ) {
    final idx = examState.currentIndex;
    final isFlagged = examState.flaggedIndices.contains(idx);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: subjectInfo.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Câu ${idx + 1} / ${examState.questions.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: subjectInfo.color,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    CurriculumCTST.getLessonTitle(question.subjectCode, question.lessonId),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  icon: Icon(
                    isFlagged ? Icons.flag : Icons.outlined_flag,
                    color: isFlagged ? Colors.orange.shade700 : Colors.grey,
                  ),
                  label: Text(
                    isFlagged ? 'Đã đánh dấu' : 'Xem lại sau',
                    style: TextStyle(
                      color: isFlagged ? Colors.orange.shade700 : Colors.grey.shade700,
                    ),
                  ),
                  onPressed: () => ref.read(activeExamProvider.notifier).toggleFlag(idx),
                ),
              ],
            ),
            const Divider(height: 24),

            // Nếu là câu hỏi Luyện Nghe Tiếng Anh (Listening TTS)
            if (question.questionType == QuestionType.listening) ...[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.shade300),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700),
                      icon: Icon(_isSpeaking ? Icons.graphic_eq : Icons.volume_up_rounded),
                      label: Text(_isSpeaking ? 'Đang đọc...' : 'Nghe bài đọc (Chuẩn)'),
                      onPressed: () => _speakAudio(question.audioScript, rate: 0.48),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.slow_motion_video),
                      label: const Text('Nghe chậm (0.7x)'),
                      onPressed: () => _speakAudio(question.audioScript, rate: 0.32),
                    ),
                  ],
                ),
              ),
            ],

            Text(
              question.questionText,
              style: const TextStyle(fontSize: 19, height: 1.5, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 22),

            // Render khu vực trả lời theo đúng 5 dạng câu hỏi
            _buildAnswerArea(examState, question, subjectInfo),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Câu trước'),
                  onPressed: idx > 0
                      ? () => ref.read(activeExamProvider.notifier).selectQuestion(idx - 1)
                      : null,
                ),
                if (idx < examState.questions.length - 1)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: subjectInfo.color),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Câu tiếp theo'),
                    onPressed: () =>
                        ref.read(activeExamProvider.notifier).selectQuestion(idx + 1),
                  )
                else
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Hoàn thành & Nộp bài'),
                    onPressed: () => _confirmAndSubmit(examState),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerArea(
    ActiveExamState examState,
    QuestionModel question,
    SubjectInfo subjectInfo,
  ) {
    final idx = examState.currentIndex;

    // 1. Dạng Sắp xếp từ thành câu hoàn chỉnh (Sentence Reordering - Tiếng Anh)
    if (question.questionType == QuestionType.sentenceOrder) {
      final selectedIndices = _selectedWordIndices[idx] ?? [];
      final currentSentence =
          selectedIndices.map((i) => question.options[i]).join(' ');

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Câu bé đã ghép (Bấm vào thẻ bên dưới để thêm, bấm "Xóa câu" để ghép lại):',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subjectInfo.color, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    currentSentence.isEmpty
                        ? 'Chạm lần lượt các thẻ từ bên dưới...'
                        : currentSentence,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: currentSentence.isEmpty ? Colors.grey : Colors.black87,
                    ),
                  ),
                ),
                if (selectedIndices.isNotEmpty)
                  IconButton(
                    tooltip: 'Xóa ghép lại từ đầu',
                    icon: const Icon(Icons.backspace_outlined, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _selectedWordIndices[idx] = [];
                      });
                      ref.read(activeExamProvider.notifier).updateAnswer(idx, '');
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(question.options.length, (wordIdx) {
              final isUsed = selectedIndices.contains(wordIdx);
              return ChoiceChip(
                label: Text(
                  question.options[wordIdx],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isUsed ? Colors.grey : Colors.black87,
                  ),
                ),
                selected: false,
                backgroundColor: isUsed ? Colors.grey.shade200 : Colors.white,
                onSelected: isUsed
                    ? null
                    : (_) {
                        final nextList = [...selectedIndices, wordIdx];
                        setState(() {
                          _selectedWordIndices[idx] = nextList;
                        });
                        final built = nextList.map((i) => question.options[i]).join(' ');
                        ref.read(activeExamProvider.notifier).updateAnswer(idx, built);
                      },
              );
            }),
          ),
        ],
      );
    }

    // 2. Dạng Trắc nghiệm 4 đáp án, Đúng/Sai, hoặc Listening có options
    if (question.options.isNotEmpty &&
        (question.questionType == QuestionType.multipleChoice ||
            question.questionType == QuestionType.trueFalse ||
            question.questionType == QuestionType.listening)) {
      return Column(
        children: List.generate(question.options.length, (optIdx) {
          final optText = question.options[optIdx];
          final label = question.questionType == QuestionType.trueFalse
              ? (optIdx == 0 ? 'Đ' : 'S')
              : String.fromCharCode(65 + optIdx);
          final selected = examState.userAnswers[idx] == optText;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () =>
                  ref.read(activeExamProvider.notifier).updateAnswer(idx, optText),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected
                      ? subjectInfo.color.withValues(alpha: 0.1)
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? subjectInfo.color : Colors.grey.shade300,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: selected ? subjectInfo.color : Colors.grey.shade300,
                      foregroundColor: selected ? Colors.white : Colors.black87,
                      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(optText, style: const TextStyle(fontSize: 17)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      );
    }

    // 3. Dạng Điền từ / Điền số (Input)
    final isMath = question.subjectCode == 'toan';
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _answerController,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: isMath ? 'Nhập đáp số của bé' : 'Nhập câu trả lời của bé',
                  hintText: isMath ? 'Ví dụ: 3/4 hoặc 12,5' : 'Gõ từ hoặc số thích hợp...',
                  suffixText: question.unit.isNotEmpty ? question.unit : null,
                ),
                onChanged: (val) =>
                    ref.read(activeExamProvider.notifier).updateAnswer(idx, val),
              ),
            ),
            if (isMath) ...[
              const SizedBox(width: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                ),
                icon: const Icon(Icons.draw),
                label: const Text('Nháp'),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const ScratchpadDialog(),
                ),
              ),
            ],
          ],
        ),
        if (isMath) ...[
          const SizedBox(height: 16),
          MathKeyboard(
            controller: _answerController,
            onChanged: (val) =>
                ref.read(activeExamProvider.notifier).updateAnswer(idx, val),
          ),
        ],
      ],
    );
  }

  Widget _buildSidebarNavigator(ActiveExamState examState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bảng điều hướng câu hỏi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Đã làm: ${examState.userAnswers.length}/${examState.questions.length} câu',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: examState.questions.length,
              itemBuilder: (context, index) {
                final isCurrent = examState.currentIndex == index;
                final isAnswered = examState.userAnswers.containsKey(index);
                final isFlagged = examState.flaggedIndices.contains(index);

                Color bg = Colors.grey.shade100;
                Color fg = Colors.black87;
                if (isFlagged) {
                  bg = Colors.orange.shade100;
                  fg = Colors.orange.shade900;
                } else if (isAnswered) {
                  bg = Colors.blue.shade600;
                  fg = Colors.white;
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () =>
                      ref.read(activeExamProvider.notifier).selectQuestion(index),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isCurrent ? Colors.black : Colors.grey.shade300,
                        width: isCurrent ? 2.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: fg),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalQuestionStrip(ActiveExamState examState) {
    return Container(
      height: 54,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: examState.questions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isCurrent = examState.currentIndex == index;
          final isAnswered = examState.userAnswers.containsKey(index);
          final isFlagged = examState.flaggedIndices.contains(index);

          Color bg = Colors.grey.shade100;
          Color fg = Colors.black87;
          if (isFlagged) {
            bg = Colors.orange.shade100;
            fg = Colors.orange.shade900;
          } else if (isAnswered) {
            bg = Colors.blue.shade600;
            fg = Colors.white;
          }

          return GestureDetector(
            onTap: () => ref.read(activeExamProvider.notifier).selectQuestion(index),
            child: Container(
              width: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCurrent ? Colors.black : Colors.grey.shade300,
                  width: isCurrent ? 2 : 1,
                ),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(fontWeight: FontWeight.bold, color: fg),
              ),
            ),
          );
        },
      ),
    );
  }
}
