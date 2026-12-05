import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/curriculum_ctst.dart';
import '../../providers/app_providers.dart';
import 'result_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(examHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch Sử Bài Đã Làm (Tất Cả Các Môn)'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Lỗi tải lịch sử: $err')),
            data: (records) {
              if (records.isEmpty) {
                return const Center(
                  child: Text(
                    'Chưa có bài làm nào được lưu.',
                    style: TextStyle(fontSize: 16),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final item = records[index];
                  final subj = CurriculumCTST.getSubjectByCode(item.subjectCode);
                  final dateStr =
                      DateFormat('dd/MM/yyyy - HH:mm').format(item.completedAt);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: subj.color.withValues(alpha: 0.14),
                        child: Text(
                          item.score.toStringAsFixed(1),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: subj.color,
                          ),
                        ),
                      ),
                      title: Text(
                        '[${subj.name}] ${item.examTitle}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Ngày làm: $dateStr • Đúng: ${item.correctCount}/${item.totalCount} câu',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ResultScreen(
                                    record: item,
                                    isFromHistory: true,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Xem chi tiết'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () => ref
                                .read(examHistoryProvider.notifier)
                                .deleteRecord(item.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
