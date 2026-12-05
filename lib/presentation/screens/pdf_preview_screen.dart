import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../models/exam_models.dart';
import '../../models/question_model.dart';
import '../../providers/app_providers.dart';
import '../../services/pdf_parser_service.dart';

class PdfPreviewScreen extends ConsumerStatefulWidget {
  final ParsedExamDraft draft;

  const PdfPreviewScreen({super.key, required this.draft});

  @override
  ConsumerState<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends ConsumerState<PdfPreviewScreen> {
  late TextEditingController _titleController;
  late String _selectedSubjectCode;
  late String _selectedLessonId;
  late List<QuestionModel> _questions;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.draft.title);
    _selectedSubjectCode = widget.draft.subjectCode;
    final subj = CurriculumCTST.getSubjectByCode(_selectedSubjectCode);
    _selectedLessonId = subj.lessons.any((l) => l.id == widget.draft.lessonId)
        ? widget.draft.lessonId
        : subj.lessons.first.id;
    _questions = List<QuestionModel>.from(widget.draft.questions);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveExam() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên bộ đề!')),
      );
      return;
    }

    final syncedQuestions = _questions
        .map((q) => q.copyWith(
              subjectCode: _selectedSubjectCode,
              lessonId: _selectedLessonId,
            ))
        .toList();

    final exam = SavedExamModel(
      id: const Uuid().v4(),
      subjectCode: _selectedSubjectCode,
      lessonId: _selectedLessonId,
      title: _titleController.text.trim(),
      sourceType: widget.draft.sourceType,
      createdAt: DateTime.now(),
      questions: syncedQuestions,
    );

    await ref.read(savedExamsProvider.notifier).addSavedExam(exam);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã lưu "${exam.title}" vào kho đề ôn tập!')),
    );
  }

  void _addEmptyQuestion() {
    setState(() {
      _questions.add(
        QuestionModel(
          id: const Uuid().v4(),
          subjectCode: _selectedSubjectCode,
          lessonId: _selectedLessonId,
          questionType: QuestionType.input,
          questionText: '',
          correctAnswer: '',
          explanation: '',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentSubj = CurriculumCTST.getSubjectByCode(_selectedSubjectCode);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiểm Tra & Gắn Thẻ Bài Học Đề Nạp'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600),
              icon: const Icon(Icons.save),
              label: const Text('LƯU BỘ ĐỀ'),
              onPressed: _saveExam,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'Tên bộ đề ôn tập'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedSubjectCode,
                              decoration: const InputDecoration(labelText: 'Môn học'),
                              items: CurriculumCTST.allSubjects
                                  .map((s) => DropdownMenuItem(
                                        value: s.code,
                                        child: Text(s.name),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final newSubj = CurriculumCTST.getSubjectByCode(val);
                                  setState(() {
                                    _selectedSubjectCode = val;
                                    _selectedLessonId = newSubj.lessons.first.id;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _selectedLessonId,
                              isExpanded: true,
                              decoration:
                                  const InputDecoration(labelText: 'Thuộc bài học SGK'),
                              items: currentSubj.lessons
                                  .map((l) => DropdownMenuItem(
                                        value: l.id,
                                        child: Text(
                                          l.title,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedLessonId = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ...List.generate(_questions.length, (index) {
                final q = _questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Câu ${index + 1}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () =>
                                  setState(() => _questions.removeAt(index)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          initialValue: q.questionText,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Nội dung đề bài'),
                          onChanged: (val) =>
                              _questions[index] = q.copyWith(questionText: val),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                initialValue: q.correctAnswer,
                                decoration:
                                    const InputDecoration(labelText: 'Đáp án đúng'),
                                onChanged: (val) => _questions[index] =
                                    _questions[index].copyWith(correctAnswer: val),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 1,
                              child: TextFormField(
                                initialValue: q.unit,
                                decoration:
                                    const InputDecoration(labelText: 'Đơn vị (nếu có)'),
                                onChanged: (val) => _questions[index] =
                                    _questions[index].copyWith(unit: val),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          initialValue: q.explanation,
                          maxLines: 2,
                          decoration: const InputDecoration(
                              labelText: 'Hướng dẫn giải (hiển thị khi bé làm sai)'),
                          onChanged: (val) => _questions[index] =
                              _questions[index].copyWith(explanation: val),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Thêm câu hỏi mới'),
                onPressed: _addEmptyQuestion,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
