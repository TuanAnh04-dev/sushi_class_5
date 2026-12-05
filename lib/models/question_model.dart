import 'dart:convert';

enum QuestionType {
  multipleChoice, // Trắc nghiệm 4 lựa chọn
  trueFalse,      // Đúng / Sai
  input,          // Điền từ / Điền số
  sentenceOrder,  // Sắp xếp từ thành câu hoàn chỉnh (Tiếng Anh)
  listening,      // Luyện nghe Tiếng Anh (TTS)
}

class QuestionModel {
  final String id;
  final String subjectCode; // 'toan', 'tieng_anh', 'khoa_hoc', 'lich_su_dia_ly', 'cong_nghe'
  final String lessonId;    // Mã bài học theo SGK Chân trời sáng tạo
  final String questionText;
  final QuestionType questionType;
  final List<String> options;
  final String correctAnswer;
  final String unit;
  final String audioScript; // Văn bản tiếng Anh để đọc TTS cho dạng listening
  final String explanation;

  const QuestionModel({
    required this.id,
    required this.subjectCode,
    required this.lessonId,
    required this.questionText,
    this.questionType = QuestionType.multipleChoice,
    this.options = const [],
    required this.correctAnswer,
    this.unit = '',
    this.audioScript = '',
    required this.explanation,
  });

  QuestionModel copyWith({
    String? id,
    String? subjectCode,
    String? lessonId,
    String? questionText,
    QuestionType? questionType,
    List<String>? options,
    String? correctAnswer,
    String? unit,
    String? audioScript,
    String? explanation,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      lessonId: lessonId ?? this.lessonId,
      questionText: questionText ?? this.questionText,
      questionType: questionType ?? this.questionType,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      unit: unit ?? this.unit,
      audioScript: audioScript ?? this.audioScript,
      explanation: explanation ?? this.explanation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject_code': subjectCode,
      'lesson_id': lessonId,
      'question_text': questionText,
      'question_type': _typeToString(questionType),
      'options': options,
      'correct_answer': correctAnswer,
      'unit': unit,
      'audio_script': audioScript,
      'explanation': explanation,
    };
  }

  factory QuestionModel.fromJson(Map<String, dynamic> json, {String? fallbackId}) {
    final rawOptions = json['options'];
    List<String> parsedOptions = [];
    if (rawOptions is List) {
      parsedOptions = rawOptions.map((e) => e.toString()).toList();
    } else if (rawOptions is String && rawOptions.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawOptions);
        if (decoded is List) {
          parsedOptions = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }

    final qType = _stringToType((json['question_type'] ?? 'multiple_choice').toString());
    if (qType == QuestionType.trueFalse && parsedOptions.isEmpty) {
      parsedOptions = ['Đúng', 'Sai'];
    }

    return QuestionModel(
      id: (json['id'] ?? fallbackId ?? DateTime.now().microsecondsSinceEpoch.toString()).toString(),
      subjectCode: (json['subject_code'] ?? 'toan').toString(),
      lessonId: (json['lesson_id'] ?? 'general').toString(),
      questionText: (json['question_text'] ?? '').toString(),
      questionType: qType,
      options: parsedOptions,
      correctAnswer: (json['correct_answer'] ?? '').toString().trim(),
      unit: (json['unit'] ?? '').toString().trim(),
      audioScript: (json['audio_script'] ?? '').toString().trim(),
      explanation: (json['explanation'] ?? 'Chưa có hướng dẫn giải chi tiết.').toString(),
    );
  }

  static String _typeToString(QuestionType type) {
    switch (type) {
      case QuestionType.multipleChoice:
        return 'multiple_choice';
      case QuestionType.trueFalse:
        return 'true_false';
      case QuestionType.input:
        return 'input';
      case QuestionType.sentenceOrder:
        return 'sentence_order';
      case QuestionType.listening:
        return 'listening';
    }
  }

  static QuestionType _stringToType(String s) {
    switch (s) {
      case 'true_false':
        return QuestionType.trueFalse;
      case 'input':
        return QuestionType.input;
      case 'sentence_order':
        return QuestionType.sentenceOrder;
      case 'listening':
        return QuestionType.listening;
      case 'multiple_choice':
      default:
        return QuestionType.multipleChoice;
    }
  }

  bool checkAnswer(String userAnswer) {
    final cleanUser = _normalize(userAnswer);
    final cleanCorrect = _normalize(correctAnswer);
    if (cleanUser.isEmpty) return false;
    if (cleanUser == cleanCorrect) return true;

    // So sánh giá trị số thập phân cho Toán / Khoa học
    final numUser = double.tryParse(cleanUser.replaceAll(',', '.'));
    final numCorrect = double.tryParse(cleanCorrect.replaceAll(',', '.'));
    if (numUser != null && numCorrect != null) {
      return (numUser - numCorrect).abs() < 0.0001;
    }

    return false;
  }

  static String _normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(' ,', ',')
        .replaceAll(', ', ',')
        .replaceAll(' ?', '?')
        .replaceAll(' .', '.')
        .replaceAll('.', ',');
  }
}
