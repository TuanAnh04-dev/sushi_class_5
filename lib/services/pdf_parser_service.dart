import 'dart:convert';
import 'dart:typed_data';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:uuid/uuid.dart';
import '../models/question_model.dart';

class ParsedExamDraft {
  final String title;
  final String subjectCode;
  final String lessonId;
  final String sourceType;
  final List<QuestionModel> questions;

  const ParsedExamDraft({
    required this.title,
    required this.subjectCode,
    required this.lessonId,
    required this.sourceType,
    required this.questions,
  });
}

class PdfParserService {
  final Uuid _uuid = const Uuid();

  ParsedExamDraft parseJsonBytes(Uint8List bytes, String fileName) {
    final content = utf8.decode(bytes);
    final decoded = jsonDecode(content);

    String title = fileName.replaceAll('.json', '');
    String subjectCode = 'toan';
    String lessonId = 'general';
    List<dynamic> rawQuestions = [];

    if (decoded is Map<String, dynamic>) {
      if (decoded['exam_title'] != null) title = decoded['exam_title'].toString();
      if (decoded['subject_code'] != null) subjectCode = decoded['subject_code'].toString();
      if (decoded['lesson_id'] != null) lessonId = decoded['lesson_id'].toString();
      if (decoded['questions'] is List) rawQuestions = decoded['questions'] as List;
    } else if (decoded is List) {
      rawQuestions = decoded;
    }

    final questions = rawQuestions.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      map['subject_code'] ??= subjectCode;
      map['lesson_id'] ??= lessonId;
      return QuestionModel.fromJson(map, fallbackId: _uuid.v4());
    }).toList();

    return ParsedExamDraft(
      title: title,
      subjectCode: subjectCode,
      lessonId: lessonId,
      sourceType: 'json',
      questions: questions,
    );
  }

  ParsedExamDraft parsePdfBytes(Uint8List bytes, String fileName) {
    final PdfDocument document = PdfDocument(inputBytes: bytes);
    final PdfTextExtractor extractor = PdfTextExtractor(document);
    final String fullText = extractor.extractText();
    document.dispose();

    final cleanTitle = fileName.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
    final questions = _extractQuestionsFromText(fullText);

    return ParsedExamDraft(
      title: cleanTitle,
      subjectCode: 'toan',
      lessonId: 'general',
      sourceType: 'pdf',
      questions: questions,
    );
  }

  List<QuestionModel> _extractQuestionsFromText(String rawText) {
    String bodyText = rawText;
    Map<int, String> extractedAnswers = {};

    final answerSectionRegex = RegExp(
      r'(?:ĐÁP ÁN|HƯỚNG DẪN CHẤM|BẢNG ĐÁP ÁN)[\s\S]*$',
      caseSensitive: false,
    );
    final answerMatch = answerSectionRegex.firstMatch(rawText);
    if (answerMatch != null) {
      final answerBlock = answerMatch.group(0) ?? '';
      bodyText = rawText.substring(0, answerMatch.start);

      final itemAnsRegex = RegExp(
        r'(?:Câu|Bài)?\s*(\d+)[\.:\)]\s*([^\n\r;]+)',
        caseSensitive: false,
      );
      for (final m in itemAnsRegex.allMatches(answerBlock)) {
        final idx = int.tryParse(m.group(1) ?? '');
        final val = (m.group(2) ?? '').trim();
        if (idx != null && val.isNotEmpty) {
          extractedAnswers[idx] = val;
        }
      }
    }

    final questionStartRegex = RegExp(
      r'(?:^|\n)\s*(?:Câu|Bài)\s*(\d+)\s*[\.:\)\-]',
      caseSensitive: false,
    );

    final matches = questionStartRegex.allMatches(bodyText).toList();
    if (matches.isEmpty) {
      return [
        QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: 'general',
          questionType: QuestionType.input,
          questionText: bodyText.trim().isEmpty
              ? 'Không đọc được văn bản (PDF có thể là file ảnh scan). Hãy nhập nội dung câu hỏi tại đây.'
              : bodyText.trim(),
          correctAnswer: '',
          explanation: 'Nhập hướng dẫn giải tại đây.',
        )
      ];
    }

    final List<QuestionModel> results = [];
    for (int i = 0; i < matches.length; i++) {
      final start = matches[i].end;
      final end = (i + 1 < matches.length) ? matches[i + 1].start : bodyText.length;
      final qNum = int.tryParse(matches[i].group(1) ?? '') ?? (i + 1);
      final block = bodyText.substring(start, end).trim();

      final mcRegex = RegExp(
        r'([\s\S]*?)\bA[\.\)]\s*([\s\S]*?)\bB[\.\)]\s*([\s\S]*?)\bC[\.\)]\s*([\s\S]*?)\bD[\.\)]\s*([\s\S]*)',
      );
      final mcMatch = mcRegex.firstMatch(block);

      if (mcMatch != null) {
        final qText = (mcMatch.group(1) ?? '').trim();
        final optA = (mcMatch.group(2) ?? '').trim();
        final optB = (mcMatch.group(3) ?? '').trim();
        final optC = (mcMatch.group(4) ?? '').trim();
        final optD = (mcMatch.group(5) ?? '').trim();
        final options = [optA, optB, optC, optD];

        String ans = extractedAnswers[qNum] ?? '';
        if (ans.toUpperCase() == 'A') ans = optA;
        if (ans.toUpperCase() == 'B') ans = optB;
        if (ans.toUpperCase() == 'C') ans = optC;
        if (ans.toUpperCase() == 'D') ans = optD;

        results.add(QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: 'general',
          questionText: qText,
          questionType: QuestionType.multipleChoice,
          options: options,
          correctAnswer: ans,
          explanation: 'Đáp án đúng: $ans',
        ));
      } else {
        results.add(QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: 'general',
          questionText: block,
          questionType: QuestionType.input,
          correctAnswer: extractedAnswers[qNum] ?? '',
          explanation: 'Nhập lời giải chi tiết cho câu $qNum.',
        ));
      }
    }

    return results;
  }
}
