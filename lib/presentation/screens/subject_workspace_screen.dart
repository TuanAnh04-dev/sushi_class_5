import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../models/exam_models.dart';
import '../../providers/app_providers.dart';
import '../../services/pdf_parser_service.dart';
import '../widgets/responsive_layout.dart';
import 'exam_screen.dart';
import 'pdf_preview_screen.dart';

class SubjectWorkspaceScreen extends ConsumerStatefulWidget {
  final SubjectInfo subject;

  const SubjectWorkspaceScreen({super.key, required this.subject});

  @override
  ConsumerState<SubjectWorkspaceScreen> createState() => _SubjectWorkspaceScreenState();
}

class _SubjectWorkspaceScreenState extends ConsumerState<SubjectWorkspaceScreen> {
  late int _maxLessonNumber;
  final Set<String> _selectedLessonIds = {};
  int _questionCount = 10;
  DifficultyLevel _difficulty = DifficultyLevel.mixed;
  TimerMode _timerMode = TimerMode.noTimer;
  int _timeLimitMinutes = 30;

  @override
  void initState() {
    super.initState();
    _maxLessonNumber = widget.subject.lessons.length >= 2 ? 2 : 1;
    _applyRangeFromLessonOneTo(_maxLessonNumber);
    _loadSavedProgress();
  }

  Future<void> _loadSavedProgress() async {
    final savedStr = await ref
        .read(databaseHelperProvider)
        .getSetting('max_lesson_${widget.subject.code}', defaultValue: '');
    final parsed = int.tryParse(savedStr);
    if (parsed != null && parsed >= 1 && parsed <= widget.subject.lessons.length && mounted) {
      setState(() {
        _maxLessonNumber = parsed;
        _applyRangeFromLessonOneTo(parsed);
      });
    }
  }

  void _applyRangeFromLessonOneTo(int targetNumber) {
    _selectedLessonIds.clear();
    for (final l in widget.subject.lessons) {
      if (l.lessonNumber <= targetNumber) {
        _selectedLessonIds.add(l.id);
      }
    }
  }

  Future<void> _onSliderChanged(double val) async {
    final numVal = val.round();
    setState(() {
      _maxLessonNumber = numVal;
      _applyRangeFromLessonOneTo(numVal);
    });
    await ref
        .read(databaseHelperProvider)
        .setSetting('max_lesson_${widget.subject.code}', numVal.toString());
    ref.invalidate(subjectSummariesProvider);
  }

  Future<void> _startExam() async {
    if (_selectedLessonIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 bài học trong SGK!')),
      );
      return;
    }

    final title =
        'Ôn tập ${widget.subject.name} (Bài 1 → Bài $_maxLessonNumber)';

    final config = ExamConfig(
      subjectCode: widget.subject.code,
      title: title,
      selectedLessonIds: _selectedLessonIds.toList(),
      questionCount: _questionCount,
      difficulty: _difficulty,
      timerMode: _timerMode,
      timeLimitMinutes: _timeLimitMinutes,
    );

    await ref.read(activeExamProvider.notifier).startGeneratedExam(config);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExamScreen()),
    );
  }

  Future<void> _pickAndImportExamFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'json'],
    );

    if (files.isEmpty) return;
    final file = files.first;
    final Uint8List bytes = await file.xFile.readAsBytes();

    final parser = PdfParserService();
    try {
      final isPdf = file.name.toLowerCase().endsWith('.pdf');
      final rawDraft = isPdf
          ? parser.parsePdfBytes(bytes, file.name)
          : parser.parseJsonBytes(bytes, file.name);

      // Gán mặc định đúng môn học hiện tại
      final updatedQuestions = rawDraft.questions
          .map((q) => q.copyWith(subjectCode: widget.subject.code))
          .toList();

      final draft = ParsedExamDraft(
        title: rawDraft.title,
        subjectCode: widget.subject.code,
        lessonId: widget.subject.lessons.first.id,
        sourceType: rawDraft.sourceType,
        questions: updatedQuestions,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfPreviewScreen(draft: draft)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi đọc file đề thi: $e')),
      );
    }
  }

  void _showAiPromptDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Prompt AI tạo đề JSON đa môn (Kèm Nghe & Ghép câu)'),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Copy câu lệnh mẫu dưới đây gửi kèm đề cương PDF/ảnh cho AI, sau đó lưu thành file .json và nạp vào ứng dụng:',
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const SelectableText(
                    CurriculumCTST.aiPromptTemplate,
                    style: TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Copy Prompt'),
            onPressed: () {
              Clipboard.setData(
                  const ClipboardData(text: CurriculumCTST.aiPromptTemplate));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã copy câu lệnh Prompt!')),
              );
            },
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subj = widget.subject;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: subj.color,
        title: Text('${subj.name} - Chân Trời Sáng Tạo'),
      ),
      body: ResponsiveLayout(
        mobileBody: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildLessonRangeCard(subj),
              const SizedBox(height: 16),
              _buildConfigCard(subj),
              const SizedBox(height: 16),
              _buildImportedExamsCard(subj),
            ],
          ),
        ),
        desktopBody: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: SingleChildScrollView(
                  child: _buildLessonRangeCard(subj),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 4,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildConfigCard(subj),
                      const SizedBox(height: 20),
                      _buildImportedExamsCard(subj),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonRangeCard(SubjectInfo subj) {
    final totalLessons = subj.lessons.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Chọn Phạm Vi Kiến Thức Theo Sách Giáo Khoa',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Thanh trượt chọn nhanh "Bé đang học đến Bài số mấy"
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: subj.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: subj.color.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bé đang học đến mục số:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: subj.color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Từ Bài 1 → Bài $_maxLessonNumber / $totalLessons',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _maxLessonNumber.toDouble(),
                    min: 1,
                    max: totalLessons.toDouble(),
                    divisions: totalLessons > 1 ? totalLessons - 1 : 1,
                    activeColor: subj.color,
                    label: 'Đến bài $_maxLessonNumber',
                    onChanged: _onSliderChanged,
                  ),
                  Text(
                    'Kéo thanh trượt để tự động chọn toàn bộ kiến thức từ đầu năm đến bài bé đang học trên lớp (hoặc tích chọn lẻ từng bài bên dưới).',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Danh sách từng bài học trong SGK
            ...subj.lessons.map((lesson) {
              final checked = _selectedLessonIds.contains(lesson.id);
              return CheckboxListTile(
                dense: true,
                activeColor: subj.color,
                value: checked,
                title: Text(
                  lesson.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  lesson.chapterTitle,
                  style: const TextStyle(fontSize: 12),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedLessonIds.add(lesson.id);
                    } else {
                      _selectedLessonIds.remove(lesson.id);
                    }
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigCard(SubjectInfo subj) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '2. Cấu Hình Đề Kiểm Tra',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const Text('Số lượng câu hỏi:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [10, 15, 20, 30].map((num) {
                return ChoiceChip(
                  label: Text('$num câu'),
                  selected: _questionCount == num,
                  onSelected: (_) => setState(() => _questionCount = num),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Chế độ tính giờ:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<TimerMode>(
              segments: const [
                ButtonSegment(value: TimerMode.noTimer, label: Text('Không tính giờ')),
                ButtonSegment(value: TimerMode.countUp, label: Text('Đếm tiến')),
                ButtonSegment(value: TimerMode.countDown, label: Text('Thi thử')),
              ],
              selected: {_timerMode},
              onSelectionChanged: (s) => setState(() => _timerMode = s.first),
            ),
            if (_timerMode == TimerMode.countDown) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Giới hạn thời gian: '),
                  DropdownButton<int>(
                    value: _timeLimitMinutes,
                    items: [15, 30, 45]
                        .map((m) => DropdownMenuItem(value: m, child: Text('$m phút')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _timeLimitMinutes = v);
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: subj.color),
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: Text('BẮT ĐẦU ÔN TẬP (${_selectedLessonIds.length} BÀI)'),
                onPressed: _startExam,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportedExamsCard(SubjectInfo subj) {
    final savedExamsAsync = ref.watch(savedExamsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '3. Đề Cương Nạp Thêm (${subj.name})',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Hướng dẫn dùng Prompt tạo đề JSON',
                  icon: const Icon(Icons.help_outline),
                  onPressed: _showAiPromptDialog,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text('Nạp đề từ file (.PDF hoặc .JSON)'),
                onPressed: _pickAndImportExamFile,
              ),
            ),
            const SizedBox(height: 10),
            savedExamsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Lỗi: $e'),
              data: (allExams) {
                final subjExams =
                    allExams.where((e) => e.subjectCode == subj.code).toList();
                if (subjExams.isEmpty) {
                  return Text(
                    'Chưa có đề nạp riêng cho môn ${subj.name}.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  );
                }

                return Column(
                  children: subjExams.map((exam) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(exam.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${exam.questions.length} câu • ${DateFormat('dd/MM/yyyy').format(exam.createdAt)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: subj.color,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                            onPressed: () {
                              ref.read(activeExamProvider.notifier).startCustomQuestionList(
                                    subjectCode: subj.code,
                                    title: exam.title,
                                    questions: exam.questions,
                                    timerMode: _timerMode,
                                    timeLimitMinutes: _timeLimitMinutes,
                                  );
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ExamScreen()),
                              );
                            },
                            child: const Text('Làm đề'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () => ref
                                .read(savedExamsProvider.notifier)
                                .deleteSavedExam(exam.id),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
