import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../models/exam_models.dart';
import '../../providers/app_providers.dart';
import '../widgets/responsive_layout.dart';
import 'exam_screen.dart';
import 'history_screen.dart';
import 'subject_workspace_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _showParentEmailDialog(BuildContext context, WidgetRef ref, String currentEmail) {
    final controller = TextEditingController(text: currentEmail);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mark_email_read_outlined, color: Color(0xFF1B4F9C)),
            SizedBox(width: 8),
            Text('Cài đặt Email Phụ Huynh'),
          ],
        ),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nhập địa chỉ Email của Ba/Mẹ. Sau khi bé làm xong bài kiểm tra, hệ thống sẽ tự động soạn sẵn bảng điểm và danh sách câu làm sai để gửi về Email này.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email nhận báo cáo',
                  hintText: 'phuhuynh@gmail.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(parentEmailProvider.notifier).saveEmail(controller.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã lưu địa chỉ Email phụ huynh!')),
                );
              }
            },
            child: const Text('Lưu Email'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final data = await ref.read(databaseHelperProvider).exportFullBackup();
    final prettyJson = const JsonEncoder.withIndent('  ').convert(data);
    await Clipboard.setData(ClipboardData(text: prettyJson));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã copy dữ liệu sao lưu JSON vào bộ nhớ tạm!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(subjectSummariesProvider);
    final analyticsAsync = ref.watch(lessonAnalyticsProvider());
    final historyAsync = ref.watch(examHistoryProvider);
    final emailAsync = ref.watch(parentEmailProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_stories_rounded),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Ôn Tập Lớp 5 - Chân Trời Sáng Tạo',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          emailAsync.when(
            data: (email) => TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: Icon(email.isEmpty ? Icons.mail_outline : Icons.mark_email_read),
              label: Text(email.isEmpty ? 'Cài Email PH' : 'Email PH'),
              onPressed: () => _showParentEmailDialog(context, ref, email),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.history_edu),
            label: const Text('Lịch sử'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sao lưu dữ liệu học tập',
            icon: const Icon(Icons.backup_outlined),
            onPressed: () => _exportBackup(context, ref),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chọn Môn Học Để Ôn Tập & Kiểm Tra',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chọn môn học bên dưới để thiết lập phạm vi "Học đến bài số mấy" theo Sách Giáo Khoa Chân trời sáng tạo.',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const SizedBox(height: 14),

                // Lưới 5 thẻ Môn học
                summariesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Lỗi tải tổng quan: $e'),
                  data: (summaries) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        int crossCount = 1;
                        if (constraints.maxWidth >= 950) {
                          crossCount = 3;
                        } else if (constraints.maxWidth >= 600) {
                          crossCount = 2;
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossCount,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: crossCount == 1 ? 2.5 : 1.85,
                          ),
                          itemCount: CurriculumCTST.allSubjects.length,
                          itemBuilder: (context, idx) {
                            final subj = CurriculumCTST.allSubjects[idx];
                            final stat = summaries[subj.code];
                            return _buildSubjectCard(context, subj, stat);
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Khu vực bên dưới: Top bài học hay sai nhất + Lịch sử gần đây
                ResponsiveLayout(
                  mobileBody: Column(
                    children: [
                      _buildWeaknessPanel(context, ref, analyticsAsync),
                      const SizedBox(height: 16),
                      _buildRecentHistoryPanel(context, historyAsync),
                    ],
                  ),
                  desktopBody: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _buildWeaknessPanel(context, ref, analyticsAsync),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 4,
                        child: _buildRecentHistoryPanel(context, historyAsync),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(
    BuildContext context,
    SubjectInfo subj,
    SubjectDashboardSummary? stat,
  ) {
    final examsTaken = stat?.examsTaken ?? 0;
    final avgScore = stat?.averageScore ?? 0.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SubjectWorkspaceScreen(subject: subj),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: subj.color.withValues(alpha: 0.14),
                    child: Icon(subj.icon, color: subj.color, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subj.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          subj.bookTitle,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16, color: subj.color),
                ],
              ),
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    examsTaken == 0
                        ? 'Chưa làm bài kiểm tra nào'
                        : 'Đã làm: $examsTaken đề • ĐTB: ${avgScore.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: examsTaken == 0 ? Colors.grey.shade600 : subj.color,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: subj.color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Vào học',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeaknessPanel(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<LessonStatItem>> analyticsAsync,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bắt Bệnh Lỗ Hổng Kiến Thức (Tất Cả Các Môn)',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Tự động xếp hạng các bài học / dạng toán bé hay làm sai nhất lên đầu để ôn tập kịp thời.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 14),
            analyticsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Lỗi thống kê: $e'),
              data: (stats) {
                if (stats.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Chưa có dữ liệu thống kê. Sau khi bé hoàn thành bài tập ở bất kỳ môn nào, hệ thống sẽ phân tích điểm yếu tại đây.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                }

                final topWeak = stats.take(6).toList();
                return Column(
                  children: topWeak.map((item) {
                    final subj = CurriculumCTST.getSubjectByCode(item.subjectCode);
                    final lessonTitle = CurriculumCTST.getLessonTitle(
                      item.subjectCode,
                      item.lessonId,
                    );
                    final acc = item.accuracyRate;
                    final barColor = acc < 60
                        ? Colors.red.shade700
                        : (acc < 80 ? Colors.orange.shade700 : Colors.green.shade700);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: subj.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  subj.name,
                                  style: TextStyle(
                                    color: subj.color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  lessonTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: acc / 100.0,
                              minHeight: 7,
                              backgroundColor: Colors.grey.shade200,
                              color: barColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Đúng: ${item.correctCount}/${item.totalAttempts} câu (${acc.toStringAsFixed(0)}%)',
                                style: const TextStyle(fontSize: 12),
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: const Icon(Icons.play_circle_outline, size: 16),
                                label: const Text('Luyện lại bài này', style: TextStyle(fontSize: 12)),
                                onPressed: () async {
                                  final config = ExamConfig(
                                    subjectCode: item.subjectCode,
                                    title: 'Khắc phục: $lessonTitle',
                                    selectedLessonIds: [item.lessonId],
                                    questionCount: 10,
                                  );
                                  await ref
                                      .read(activeExamProvider.notifier)
                                      .startGeneratedExam(config);
                                  if (!context.mounted) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const ExamScreen()),
                                  );
                                },
                              ),
                            ],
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

  Widget _buildRecentHistoryPanel(
    BuildContext context,
    AsyncValue<List<ExamResultRecord>> historyAsync,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Bài Làm Gần Đây',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ),
                  child: const Text('Xem tất cả'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Lỗi: $e'),
              data: (records) {
                if (records.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Chưa có bài làm nào được lưu.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                }

                return Column(
                  children: records.take(5).map((r) {
                    final subj = CurriculumCTST.getSubjectByCode(r.subjectCode);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: subj.color.withValues(alpha: 0.14),
                        child: Text(
                          r.score.toStringAsFixed(1),
                          style: TextStyle(
                            color: subj.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Text(
                        r.examTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${subj.name} • ${DateFormat('dd/MM HH:mm').format(r.completedAt)}',
                        style: const TextStyle(fontSize: 12),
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
