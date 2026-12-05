import 'dart:math';
import 'package:uuid/uuid.dart';

import '../core/constants/curriculum_ctst.dart';
import '../models/exam_models.dart';
import '../models/question_model.dart';

class MultiSubjectBankService {
  final Random _rng = Random();
  final Uuid _uuid = const Uuid();

  List<QuestionModel> generateExamQuestions({
    required String subjectCode,
    required List<String> selectedLessonIds,
    required int count,
    required DifficultyLevel difficulty,
    List<SavedExamModel> savedExamsForSubject = const [],
  }) {
    final subject = CurriculumCTST.getSubjectByCode(subjectCode);
    final activeLessonIds = selectedLessonIds.isEmpty
        ? subject.lessons.take(2).map((l) => l.id).toList()
        : selectedLessonIds;

    // Thu thập thêm câu hỏi người dùng đã nạp từ PDF/JSON thuộc các bài đã chọn
    final List<QuestionModel> userImportedPool = [];
    for (final exam in savedExamsForSubject) {
      for (final q in exam.questions) {
        if (activeLessonIds.contains(q.lessonId) || q.lessonId == 'general') {
          userImportedPool.add(q.copyWith(id: _uuid.v4()));
        }
      }
    }

    if (subjectCode == 'toan') {
      return _generateMathQuestions(activeLessonIds, count, difficulty, userImportedPool);
    }

    // Với 4 môn còn lại: Kết hợp ngân hàng câu hỏi CTST tích hợp sẵn + câu hỏi PDF/JSON đã nạp
    final List<QuestionModel> builtInPool = _getBuiltInPoolForSubject(subjectCode)
        .where((q) => activeLessonIds.contains(q.lessonId))
        .toList();

    final combinedPool = [...builtInPool, ...userImportedPool];
    if (combinedPool.isEmpty) {
      // Fallback lấy tất cả câu hỏi của môn đó nếu phạm vi bài hẹp
      combinedPool.addAll(_getBuiltInPoolForSubject(subjectCode));
    }

    combinedPool.shuffle(_rng);
    final List<QuestionModel> picked = [];
    for (int i = 0; i < count; i++) {
      final template = combinedPool[i % combinedPool.length];
      // Xáo trộn lại thẻ từ nếu là câu hỏi sắp xếp câu Tiếng Anh
      if (template.questionType == QuestionType.sentenceOrder) {
        final shuffledWords = List<String>.from(template.options)..shuffle(_rng);
        picked.add(template.copyWith(id: _uuid.v4(), options: shuffledWords));
      } else {
        picked.add(template.copyWith(id: _uuid.v4()));
      }
    }
    return picked;
  }

  // ==================== BỘ SINH ĐỀ TOÁN 5 ====================

  List<QuestionModel> _generateMathQuestions(
    List<String> lessonIds,
    int count,
    DifficultyLevel difficulty,
    List<QuestionModel> extraPool,
  ) {
    final subject = CurriculumCTST.getSubjectByCode('toan');
    final List<QuestionModel> results = [];

    for (int i = 0; i < count; i++) {
      if (extraPool.isNotEmpty && i % 4 == 3) {
        results.add(extraPool[_rng.nextInt(extraPool.length)].copyWith(id: _uuid.v4()));
        continue;
      }
      final lessonId = lessonIds[i % lessonIds.length];
      final lesson = subject.lessons.firstWhere(
        (l) => l.id == lessonId,
        orElse: () => subject.lessons.first,
      );
      final subCodes = lesson.subtopicCodes.isEmpty ? ['ps_cong_tru'] : lesson.subtopicCodes;
      final subCode = subCodes[_rng.nextInt(subCodes.length)];
      final isAdv = difficulty == DifficultyLevel.advanced ||
          (difficulty == DifficultyLevel.mixed && _rng.nextBool());

      results.add(_genMathByCode(lessonId, subCode, isAdv));
    }
    results.shuffle(_rng);
    return results;
  }

  int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  String _fmtFrac(int num, int den) {
    final g = _gcd(num, den);
    final n = num ~/ g;
    final d = den ~/ g;
    return d == 1 ? '$n' : '$n/$d';
  }

  String _fmtDec(double v) {
    String s = v.toStringAsFixed(3);
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
    return s.replaceAll('.', ',');
  }

  QuestionModel _genMathByCode(String lessonId, String subCode, bool isAdv) {
    switch (subCode) {
      case 'ps_cong_tru':
      case 'ps_nhan_chia':
      case 'ps_hon_so':
      case 'ps_tim_x':
        final d1 = _rng.nextInt(6) + 2;
        final d2 = isAdv ? (_rng.nextInt(6) + 3) : d1;
        final n1 = _rng.nextInt(d1 - 1) + 1;
        final n2 = _rng.nextInt(d2 - 1) + 1;
        final common = d1 * d2 ~/ _gcd(d1, d2);
        final resNum = n1 * (common ~/ d1) + n2 * (common ~/ d2);
        final ans = _fmtFrac(resNum, common);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tính và rút gọn tối giản: $n1/$d1 + $n2/$d2',
          correctAnswer: ans,
          explanation: 'Quy đồng mẫu số chung là $common: ${n1 * (common ~/ d1)}/$common + ${n2 * (common ~/ d2)}/$common = $resNum/$common. Rút gọn được: $ans.',
        );

      case 'stp_cong_tru':
        final a = (_rng.nextInt(4000) + 500) / 100.0;
        final b = (_rng.nextInt(2500) + 150) / 100.0;
        final ans = _fmtDec(a + b);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tính: ${_fmtDec(a)} + ${_fmtDec(b)}',
          correctAnswer: ans,
          explanation: 'Đặt tính thẳng dấu phẩy rồi cộng như số tự nhiên: ${_fmtDec(a)} + ${_fmtDec(b)} = $ans.',
        );

      case 'stp_nhan':
      case 'stp_chia':
      case 'stp_tinh_nham':
        final a = (_rng.nextInt(80) + 12) / 10.0;
        final b = (_rng.nextInt(7) + 2).toDouble();
        final ans = _fmtDec(a * b);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tính: ${_fmtDec(a)} × ${_fmtDec(b)}',
          correctAnswer: ans,
          explanation: 'Nhân như số tự nhiên rồi tách dấu phẩy ở tích theo phần thập phân của thừa số: $ans.',
        );

      case 'dl_dien_tich':
      case 'dl_do_dai_khoi_luong':
        final ha = _rng.nextInt(8) + 1;
        final m2 = (_rng.nextInt(80) + 10) * 100;
        final ans = _fmtDec(ha + m2 / 10000.0);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Viết số thập phân thích hợp: ${ha}ha ${m2}m² = ... ha',
          correctAnswer: ans,
          unit: 'ha',
          explanation: '1 ha = 10 000 m² nên ${m2}m² = ${_fmtDec(m2 / 10000.0)} ha. Vậy kết quả là $ans ha.',
        );

      case 'hh_tam_giac_thang':
      case 'hh_hinh_tron':
        final r = _rng.nextInt(7) + 2;
        final ans = _fmtDec(r * r * 3.14);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tính diện tích hình tròn có bán kính r = ${r}cm (lấy pi = 3,14):',
          correctAnswer: ans,
          unit: 'cm²',
          explanation: 'Diện tích hình tròn S = r × r × 3,14 = $r × $r × 3,14 = $ans (cm²).',
        );

      case 'dl_the_tich_thoi_gian':
      case 'hh_hinh_khoi':
        final a = _rng.nextInt(6) + 2;
        final v = a * a * a;
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tính thể tích hình lập phương có cạnh ${a}dm:',
          correctAnswer: '$v',
          unit: 'dm³',
          explanation: 'Thể tích hình lập phương V = a × a × a = $a × $a × $a = $v (dm³).',
        );

      case 'lv_chuyen_dong':
        final v = (_rng.nextInt(5) + 3) * 10;
        final t = _rng.nextInt(4) + 2;
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Một ô tô đi với vận tốc $v km/giờ trong $t giờ. Tính quãng đường ô tô đi được (km):',
          correctAnswer: '${v * t}',
          unit: 'km',
          explanation: 'Quãng đường s = v × t = $v × $t = ${v * t} (km).',
        );

      case 'lv_tong_hieu_ti':
      case 'lv_ti_so_phan_tram':
      default:
        final total = (_rng.nextInt(6) + 2) * 50;
        final p = [10, 20, 25, 50][_rng.nextInt(4)];
        final ans = _fmtDec(total * p / 100.0);
        return QuestionModel(
          id: _uuid.v4(),
          subjectCode: 'toan',
          lessonId: lessonId,
          questionType: QuestionType.input,
          questionText: 'Tìm $p% của $total:',
          correctAnswer: ans,
          explanation: 'Ta lấy $total × $p : 100 = $ans.',
        );
    }
  }

  // ==================== NGÂN HÀNG CÂU HỎI MẪU 4 MÔN CHÂN TRỜI SÁNG TẠO ====================

  List<QuestionModel> _getBuiltInPoolForSubject(String subjectCode) {
    switch (subjectCode) {
      case 'tieng_anh':
        return _englishPool;
      case 'khoa_hoc':
        return _sciencePool;
      case 'lich_su_dia_ly':
        return _historyGeoPool;
      case 'cong_nghe':
        return _techPool;
      default:
        return [];
    }
  }

  static final List<QuestionModel> _englishPool = [
    // Unit 0 - Starter
    const QuestionModel(
      id: 'en_q1',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u0',
      questionType: QuestionType.sentenceOrder,
      questionText: 'Sắp xếp các từ sau thành câu hoàn chỉnh (Thì quá khứ đơn):',
      options: ['went', 'Yesterday,', 'to', 'we', 'zoo.', 'the'],
      correctAnswer: 'Yesterday, we went to the zoo.',
      explanation: 'Trạng từ chỉ thời gian (Yesterday,) + Chủ ngữ (we) + Động từ quá khứ của go (went) + to the zoo.',
    ),
    const QuestionModel(
      id: 'en_q2',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u0',
      questionType: QuestionType.multipleChoice,
      questionText: 'Choose the correct word: "My sister _____ ten years old last year."',
      options: ['was', 'were', 'is', 'are'],
      correctAnswer: 'was',
      explanation: '"Last year" (năm ngoái) là dấu hiệu của thì quá khứ đơn. Chủ ngữ số ít "My sister" đi với "was".',
    ),
    // Unit 1 - Jim's day
    const QuestionModel(
      id: 'en_q3',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u1',
      questionType: QuestionType.sentenceOrder,
      questionText: 'Sắp xếp thành câu hỏi về giờ giấc sinh hoạt hằng ngày:',
      options: ['do', 'What', 'time', 'get', 'you', 'up?'],
      correctAnswer: 'What time do you get up?',
      explanation: 'Cấu trúc hỏi giờ làm gì: What time + do/does + S + V (nguyên mẫu)?',
    ),
    const QuestionModel(
      id: 'en_q4',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u1',
      questionType: QuestionType.listening,
      questionText: 'Nghe đoạn đọc tiếng Anh và chọn hoạt động Jim làm lúc 6 giờ 30 sáng:',
      audioScript: 'Hi, I am Jim. Every morning, I get up at six o clock and I brush my teeth at six thirty.',
      options: ['Brush his teeth', 'Walk to school', 'Have dinner', 'Watch TV'],
      correctAnswer: 'Brush his teeth',
      explanation: 'Đoạn nghe: "I brush my teeth at six thirty" (Mình đánh răng lúc 6 giờ 30).',
    ),
    // Unit 2 - Places to go
    const QuestionModel(
      id: 'en_q5',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u2',
      questionType: QuestionType.multipleChoice,
      questionText: 'Choose the correct preposition: "We always go to the swimming pool _____ Sundays."',
      options: ['on', 'in', 'at', 'to'],
      correctAnswer: 'on',
      explanation: 'Trước các thứ trong tuần (Mondays, Sundays...) ta luôn dùng giới từ "on".',
    ),
    const QuestionModel(
      id: 'en_q6',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u2',
      questionType: QuestionType.listening,
      questionText: 'Nghe và chọn địa điểm bạn Lan thích đến để đọc sách:',
      audioScript: 'Lan never goes to the shopping mall. She always goes to the library on Saturdays to read books.',
      options: ['The library', 'The shopping mall', 'The playground', 'The café'],
      correctAnswer: 'The library',
      explanation: 'Đoạn nghe: "She always goes to the library on Saturdays to read books."',
    ),
    // Unit 3 - Could you give me a melon, please?
    const QuestionModel(
      id: 'en_q7',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u3',
      questionType: QuestionType.sentenceOrder,
      questionText: 'Sắp xếp thành câu lời mời / yêu cầu lịch sự:',
      options: ['some', 'Could', 'have', 'I', 'water,', 'please?'],
      correctAnswer: 'Could I have some water, please?',
      explanation: 'Cấu trúc xin phép lịch sự: Could I have + some + danh từ không đếm được/số nhiều + please?',
    ),
    // Unit 4 & 5 - Transport & Past Simple
    const QuestionModel(
      id: 'en_q8',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u4',
      questionType: QuestionType.trueFalse,
      questionText: 'Đúng hay Sai: Trong câu "There weren’t any cars 200 years ago", từ "weren’t" được dùng đúng ngữ pháp.',
      options: ['Đúng', 'Sai'],
      correctAnswer: 'Đúng',
      explanation: '"Cars" là danh từ số nhiều ở quá khứ ("200 years ago"), nên dùng "weren’t any cars" là hoàn toàn chính xác.',
    ),
    const QuestionModel(
      id: 'en_q9',
      subjectCode: 'tieng_anh',
      lessonId: 'en_u5',
      questionType: QuestionType.input,
      questionText: 'Chia động từ trong ngoặc ở thì quá khứ đơn: "Last summer, my family (visit) _____ Ha Long Bay."',
      correctAnswer: 'visited',
      explanation: 'Động từ có quy tắc "visit" khi chuyển sang thì quá khứ đơn ta thêm đuôi "-ed" thành "visited".',
    ),
  ];

  static final List<QuestionModel> _sciencePool = [
    const QuestionModel(
      id: 'kh_q1',
      subjectCode: 'khoa_hoc',
      lessonId: 'kh_b1',
      questionType: QuestionType.multipleChoice,
      questionText: 'Thành phần nào của đất giúp cung cấp chất dinh dưỡng cần thiết cho cây trồng phát triển tốt?',
      options: ['Chất mùn và chất khoáng', 'Chỉ có sỏi và đá cuội', 'Nhựa và ni-lông', 'Kim loại nặng'],
      correctAnswer: 'Chất mùn và chất khoáng',
      explanation: 'Đất gồm chất khoáng, chất mùn, không khí, nước... Trong đó chất mùn và chất khoáng cung cấp dinh dưỡng cho cây.',
    ),
    const QuestionModel(
      id: 'kh_q2',
      subjectCode: 'khoa_hoc',
      lessonId: 'kh_b2',
      questionType: QuestionType.trueFalse,
      questionText: 'Đúng hay Sai: Trồng cây gây rừng và làm ruộng bậc thang ở vùng đồi núi giúp hạn chế xói mòn đất.',
      options: ['Đúng', 'Sai'],
      correctAnswer: 'Đúng',
      explanation: 'Rễ cây giữ đất và ruộng bậc thang làm giảm tốc độ dòng nước chảy, giúp chống xói mòn đất hiệu quả.',
    ),
    const QuestionModel(
      id: 'kh_q3',
      subjectCode: 'khoa_hoc',
      lessonId: 'kh_b3',
      questionType: QuestionType.multipleChoice,
      questionText: 'Trường hợp nào dưới đây tạo thành một dung dịch?',
      options: ['Hòa tan hoàn toàn đường vào nước', 'Trộn cát với sỏi', 'Trộn gạo với đỗ đen', 'Cho dầu ăn vào nước'],
      correctAnswer: 'Hòa tan hoàn toàn đường vào nước',
      explanation: 'Dung dịch là hỗn hợp chất lỏng với chất rắn bị hòa tan và phân bố đều (như nước đường, nước muối).',
    ),
    const QuestionModel(
      id: 'kh_q4',
      subjectCode: 'khoa_hoc',
      lessonId: 'kh_b4',
      questionType: QuestionType.trueFalse,
      questionText: 'Đúng hay Sai: Đinh sắt để lâu ngoài không khí ẩm bị gỉ sét là hiện tượng biến đổi hóa học (tạo ra chất mới).',
      options: ['Đúng', 'Sai'],
      correctAnswer: 'Đúng',
      explanation: 'Sắt tác dụng với oxi và hơi nước tạo thành gỉ sắt (chất mới có tính chất khác hẳn sắt ban đầu).',
    ),
    const QuestionModel(
      id: 'kh_q5',
      subjectCode: 'khoa_hoc',
      lessonId: 'kh_b6',
      questionType: QuestionType.multipleChoice,
      questionText: 'Khi phát hiện người bị điện giật, việc đầu tiên cần làm ngay lập tức là gì?',
      options: ['Ngắt nguồn điện (cầu dao, aptomat) hoặc dùng vật cách điện khô gạt dây điện ra', 'Chạy lại dùng tay không kéo nạn nhân ra', 'Dội nước lạnh vào người nạn nhân', 'Gọi điện thoại xong mới tìm cách ngắt điện'],
      correctAnswer: 'Ngắt nguồn điện (cầu dao, aptomat) hoặc dùng vật cách điện khô gạt dây điện ra',
      explanation: 'Tuyệt đối không chạm trực tiếp vào người bị điện giật khi chưa ngắt nguồn điện để tránh bị điện giật theo.',
    ),
  ];

  static final List<QuestionModel> _historyGeoPool = [
    const QuestionModel(
      id: 'lsdl_q1',
      subjectCode: 'lich_su_dia_ly',
      lessonId: 'lsdl_b1',
      questionType: QuestionType.multipleChoice,
      questionText: 'Phần đất liền của nước ta giáp với những quốc gia nào?',
      options: ['Trung Quốc, Lào, Cam-pu-chia', 'Trung Quốc, Thái Lan, Lào', 'Lào, Cam-pu-chia, Mi-an-ma', 'Trung Quốc, Ma-lai-xi-a, Lào'],
      correctAnswer: 'Trung Quốc, Lào, Cam-pu-chia',
      explanation: 'Phía Bắc Việt Nam giáp Trung Quốc; phía Tây giáp Lào và Cam-pu-chia; phía Đông và Nam giáp Biển Đông.',
    ),
    const QuestionModel(
      id: 'lsdl_q2',
      subjectCode: 'lich_su_dia_ly',
      lessonId: 'lsdl_b2',
      questionType: QuestionType.trueFalse,
      questionText: 'Đúng hay Sai: Hai quần đảo xa bờ lớn nhất của nước ta là quần đảo Hoàng Sa (Đà Nẵng) và quần đảo Trường Sa (Khánh Hòa).',
      options: ['Đúng', 'Sai'],
      correctAnswer: 'Đúng',
      explanation: 'Hoàng Sa và Trường Sa là hai quần đảo thiêng liêng thuộc chủ quyền của Việt Nam trên Biển Đông.',
    ),
    const QuestionModel(
      id: 'lsdl_q3',
      subjectCode: 'lich_su_dia_ly',
      lessonId: 'lsdl_b3',
      questionType: QuestionType.multipleChoice,
      questionText: 'Nước ta có bao nhiêu dân tộc anh em cùng chung sống?',
      options: ['54 dân tộc', '52 dân tộc', '63 dân tộc', '45 dân tộc'],
      correctAnswer: '54 dân tộc',
      explanation: 'Việt Nam có 54 dân tộc anh em, trong đó dân tộc Kinh chiếm khoảng 85% dân số.',
    ),
    const QuestionModel(
      id: 'lsdl_q4',
      subjectCode: 'lich_su_dia_ly',
      lessonId: 'lsdl_b4',
      questionType: QuestionType.multipleChoice,
      questionText: 'Nhà nước đầu tiên trong lịch sử dân tộc Việt Nam có tên là gì?',
      options: ['Văn Lang', 'Âu Lạc', 'Đại Cồ Việt', 'Đại Việt'],
      correctAnswer: 'Văn Lang',
      explanation: 'Khoảng thế kỉ VII TCN, các Vua Hùng lập nên nhà nước Văn Lang - nhà nước đầu tiên của nước ta.',
    ),
    const QuestionModel(
      id: 'lsdl_q5',
      subjectCode: 'lich_su_dia_ly',
      lessonId: 'lsdl_b6',
      questionType: QuestionType.input,
      questionText: 'Chiến thắng lịch sử Điện Biên Phủ "lừng lẫy năm châu, chấn động địa cầu" diễn ra vào năm nào?',
      correctAnswer: '1954',
      explanation: 'Ngày 7/5/1954, quân và dân ta giành thắng lợi quyết định tại Chiến dịch Điện Biên Phủ.',
    ),
  ];

  static final List<QuestionModel> _techPool = [
    const QuestionModel(
      id: 'cn_q1',
      subjectCode: 'cong_nghe',
      lessonId: 'cn_b1',
      questionType: QuestionType.multipleChoice,
      questionText: 'Sản phẩm công nghệ nào dưới đây giúp bảo quản thực phẩm tươi lâu hơn trong gia đình?',
      options: ['Tủ lạnh', 'Quạt điện', 'Bàn là', 'Máy hút bụi'],
      correctAnswer: 'Tủ lạnh',
      explanation: 'Tủ lạnh tạo môi trường nhiệt độ thấp giúp làm chậm quá trình hư hỏng của thực phẩm.',
    ),
    const QuestionModel(
      id: 'cn_q2',
      subjectCode: 'cong_nghe',
      lessonId: 'cn_b2',
      questionType: QuestionType.multipleChoice,
      questionText: 'Ai là nhà sáng chế nổi tiếng đã phát minh ra bóng đèn sợi đốt thương mại và máy hát?',
      options: ['Thomas Edison', 'James Watt', 'Alexander Graham Bell', 'Karl Benz'],
      correctAnswer: 'Thomas Edison',
      explanation: 'Thomas Edison (Mỹ) là nhà sáng chế vĩ đại gắn liền với phát minh bóng đèn điện.',
    ),
    const QuestionModel(
      id: 'cn_q3',
      subjectCode: 'cong_nghe',
      lessonId: 'cn_b5',
      questionType: QuestionType.trueFalse,
      questionText: 'Đúng hay Sai: Khi gọi điện thoại cho người khác, ta nên nói năng lễ phép, rõ ràng và không gọi vào giờ nghỉ ngơi (trưa muộn, đêm khuya) trừ trường hợp khẩn cấp.',
      options: ['Đúng', 'Sai'],
      correctAnswer: 'Đúng',
      explanation: 'Đây là quy tắc văn minh, lịch sự và an toàn khi sử dụng điện thoại.',
    ),
    const QuestionModel(
      id: 'cn_q4',
      subjectCode: 'cong_nghe',
      lessonId: 'cn_b6',
      questionType: QuestionType.multipleChoice,
      questionText: 'Ngăn đá của tủ lạnh thường dùng để bảo quản loại thực phẩm nào?',
      options: ['Thịt, cá tươi sống cần cấp đông và làm đá', 'Rau xanh và trái cây tươi ăn ngay', 'Trứng gà và sữa tươi', 'Gia vị khô'],
      correctAnswer: 'Thịt, cá tươi sống cần cấp đông và làm đá',
      explanation: 'Ngăn đá có nhiệt độ dưới 0°C dùng để làm đá và cấp đông thịt, cá dài ngày.',
    ),
  ];
}
