import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/curriculum_ctst.dart';
import '../models/exam_models.dart';

class EmailReportService {
  static Future<bool> sendExamReportEmail({
    required String parentEmail,
    required ExamResultRecord record,
  }) async {
    final subjectInfo = CurriculumCTST.getSubjectByCode(record.subjectCode);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(record.completedAt);
    final durationStr = record.durationSeconds == null
        ? 'Không tính giờ'
        : '${record.durationSeconds! ~/ 60} phút ${record.durationSeconds! % 60} giây';

    final emailSubject =
        '[Kết quả học tập Lớp 5] Môn ${subjectInfo.name} - Điểm: ${record.score}/10';

    final buffer = StringBuffer();
    buffer.writeln('Kính gửi Ba/Mẹ,');
    buffer.writeln('');
    buffer.writeln('Bé vừa hoàn thành bài ôn tập trên hệ thống Chân trời sáng tạo Lớp 5:');
    buffer.writeln('- Môn học: ${subjectInfo.name}');
    buffer.writeln('- Bài kiểm tra: ${record.examTitle}');
    buffer.writeln('- Thời gian hoàn thành: $dateStr ($durationStr)');
    buffer.writeln('- Kết quả: ${record.score}/10 điểm (Đúng ${record.correctCount}/${record.totalCount} câu)');
    buffer.writeln('');

    final wrongItems = record.details.where((d) => !d.isCorrect).toList();
    if (wrongItems.isEmpty) {
      buffer.writeln('Tuyệt vời! Bé đã làm đúng 100% tất cả các câu hỏi trong bài này.');
    } else {
      buffer.writeln('=== CHI TIẾT CÁC CÂU BÉ LÀM SAI CẦN LƯU Ý (${wrongItems.length} câu) ===');
      for (int i = 0; i < wrongItems.length; i++) {
        final item = wrongItems[i];
        buffer.writeln('${i + 1}. Câu hỏi: ${item.question.questionText}');
        buffer.writeln('   -> Bé trả lời: ${item.userAnswer.isEmpty ? "(Bỏ trống)" : item.userAnswer}');
        buffer.writeln('   -> Đáp án đúng: ${item.question.correctAnswer}');
        buffer.writeln('   -> Giải thích: ${item.question.explanation}');
        buffer.writeln('');
      }
    }

    final uri = Uri(
      scheme: 'mailto',
      path: parentEmail.trim(),
      query: _encodeQueryParameters(<String, String>{
        'subject': emailSubject,
        'body': buffer.toString(),
      }),
    );

    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri);
    }
    return false;
  }

  static String _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}
