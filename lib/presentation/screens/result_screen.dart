import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../models/exam_models.dart';
import '../../models/question_model.dart';
import '../../providers/app_providers.dart';
import '../../services/email_report_service.dart';
import 'exam_screen.dart';

class ResultScreen extends ConsumerWidget {
  final ExamResultRecord record;
  final bool isFromHistory;

  const ResultScreen({
    super.key,
    required this.record,
    this.isFromHistory = false,
  });

  String _formatDuration(int? seconds) {
    if (seconds == null) return 'Không tính giờ';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}p ${s}s';
  }

  Future<void> _handleSendEmail(BuildContext context, WidgetRef ref) async {
    String email = await ref.read(databaseHelperProvider).getSetting('parent_email');
    if (email.isEmpty && context.mounted) {
      final controller = TextEditingController();
      final entered = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Nhập Email Phụ Huynh'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Địa chỉ Email nhận kết quả',
              hintText: 'phuhuynh@gmail.com',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Tiếp tục gửi'),
            ),
          ],
        ),
      );
      if (entered == null || entered.isEmpty) return;
      email = entered;
      await ref.read(parentEmailProvider.notifier).saveEmail(email);
    }

    final ok = await EmailReportService.sendExamReportEmail(
      parentEmail: email,
      record: record,
    );

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không tìm thấy ứng dụng Mail mặc định trên thiết bị này.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wrongDetails = record.details.where((d) => !d.isCorrect).toList();
    final subjectInfo = CurriculumCTST.getSubjectByCode(record.subjectCode);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: subjectInfo.color,
        title: const Text('Kết Quả & Giải Chi Tiết'),
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            if (isFromHistory) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: record.score >= 8.0
                    ? Colors.green.shade50
                    : (record.score >= 5.0 ? Colors.blue.shade50 : Colors.orange.shade50),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${subjectInfo.name.toUpperCase()} • ${record.examTitle}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatBox(
                            label: 'Điểm số',
                            value: '${record.score}/10',
                            color: record.score >= 8.0
                                ? Colors.green.shade800
                                : subjectInfo.color,
                          ),
                          _buildStatBox(
                            label: 'Số câu đúng',
                            value: '${record.correctCount}/${record.totalCount}',
                            color: Colors.black87,
                          ),
                          _buildStatBox(
                            label: 'Thời gian',
                            value: _formatDuration(record.durationSeconds),
                            color: Colors.grey.shade800,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B4F9C),
                            ),
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('Gửi kết quả qua Email cho Ba/Mẹ'),
                            onPressed: () => _handleSendEmail(context, ref),
                          ),
                          if (wrongDetails.isNotEmpty)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                              ),
                              icon: const Icon(Icons.refresh),
                              label: Text('Luyện lại ${wrongDetails.length} câu sai'),
                              onPressed: () {
                                final retryQuestions =
                                    wrongDetails.map((d) => d.question).toList();
                                ref.read(activeExamProvider.notifier).startCustomQuestionList(
                                      subjectCode: record.subjectCode,
                                      title: 'Ôn lại câu sai: ${record.examTitle}',
                                      questions: retryQuestions,
                                      timerMode: TimerMode.noTimer,
                                    );
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(builder: (_) => const ExamScreen()),
                                );
                              },
                            ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.home_outlined),
                            label: const Text('Về Dashboard'),
                            onPressed: () =>
                                Navigator.of(context).popUntil((route) => route.isFirst),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Chi tiết từng câu hỏi & Lời giải:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ...List.generate(record.details.length, (index) {
                final detail = record.details[index];
                final q = detail.question;
                final isOk = detail.isCorrect;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isOk ? Colors.green.shade300 : Colors.red.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isOk ? Icons.check_circle : Icons.cancel,
                              color: isOk ? Colors.green.shade700 : Colors.red.shade700,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Câu ${index + 1} • ${CurriculumCTST.getLessonTitle(q.subjectCode, q.lessonId)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isOk ? Colors.green.shade800 : Colors.red.shade800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          q.questionText,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        if (q.questionType == QuestionType.listening &&
                            q.audioScript.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Nội dung bài nghe (Transcript): "${q.audioScript}"',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.teal.shade800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          children: [
                            Text(
                              'Bé trả lời: ${detail.userAnswer.isEmpty ? "(Bỏ trống)" : "${detail.userAnswer} ${q.unit}"}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isOk ? Colors.green.shade800 : Colors.red.shade700,
                              ),
                            ),
                            if (!isOk)
                              Text(
                                'Đáp án đúng: ${q.correctAnswer} ${q.unit}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                          ],
                        ),
                        if (!isOk) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.lightbulb,
                                        size: 18, color: Colors.amber.shade900),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Hướng dẫn giải chi tiết:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  q.explanation,
                                  style: const TextStyle(height: 1.45, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
