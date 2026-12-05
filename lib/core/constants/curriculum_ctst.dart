import 'package:flutter/material.dart';

enum SubjectId {
  toan,
  tiengAnh,
  khoaHoc,
  lichSuDiaLy,
  congNghe,
}

class SubjectInfo {
  final SubjectId id;
  final String code;
  final String name;
  final String bookTitle;
  final Color color;
  final IconData icon;
  final List<LessonItem> lessons;

  const SubjectInfo({
    required this.id,
    required this.code,
    required this.name,
    required this.bookTitle,
    required this.color,
    required this.icon,
    required this.lessons,
  });
}

class LessonItem {
  final String id;
  final String subjectCode;
  final int lessonNumber;
  final String chapterTitle;
  final String title;
  final List<String> subtopicCodes; // Dùng cho Toán hoặc phân mảng Tiếng Anh

  const LessonItem({
    required this.id,
    required this.subjectCode,
    required this.lessonNumber,
    required this.chapterTitle,
    required this.title,
    this.subtopicCodes = const [],
  });
}

class CurriculumCTST {
  static const List<SubjectInfo> allSubjects = [
    // 1. TOÁN 5 (CHÂN TRỜI SÁNG TẠO)
    SubjectInfo(
      id: SubjectId.toan,
      code: 'toan',
      name: 'Toán',
      bookTitle: 'Toán 5 - Chân trời sáng tạo',
      color: Color(0xFF1E56A0),
      icon: Icons.calculate_rounded,
      lessons: [
        LessonItem(id: 'toan_b1', subjectCode: 'toan', lessonNumber: 1, chapterTitle: 'Chương 1: Ôn tập & Bổ sung', title: 'Bài 1-5: Phân số & Hỗn số (Cộng, trừ, nhân, chia)', subtopicCodes: ['ps_cong_tru', 'ps_nhan_chia', 'ps_hon_so', 'ps_tim_x']),
        LessonItem(id: 'toan_b2', subjectCode: 'toan', lessonNumber: 2, chapterTitle: 'Chương 1: Ôn tập & Bổ sung', title: 'Bài 6-12: Giải toán Tổng - Tỉ, Hiệu - Tỉ & Tỉ số phần trăm', subtopicCodes: ['lv_tong_hieu_ti', 'lv_ti_so_phan_tram']),
        LessonItem(id: 'toan_b3', subjectCode: 'toan', lessonNumber: 3, chapterTitle: 'Chương 1: Ôn tập & Bổ sung', title: 'Bài 13-17: Đơn vị đo diện tích (ha, km², m²)', subtopicCodes: ['dl_dien_tich', 'dl_do_dai_khoi_luong']),
        LessonItem(id: 'toan_b4', subjectCode: 'toan', lessonNumber: 4, chapterTitle: 'Chương 2: Số thập phân', title: 'Bài 18-28: Cộng, trừ số thập phân', subtopicCodes: ['stp_cong_tru']),
        LessonItem(id: 'toan_b5', subjectCode: 'toan', lessonNumber: 5, chapterTitle: 'Chương 2: Số thập phân', title: 'Bài 29-38: Nhân, chia số thập phân & Tính nhẩm', subtopicCodes: ['stp_nhan', 'stp_chia', 'stp_tinh_nham']),
        LessonItem(id: 'toan_b6', subjectCode: 'toan', lessonNumber: 6, chapterTitle: 'Chương 3: Hình tam giác, hình thang, hình tròn', title: 'Bài 39-52: Diện tích tam giác, hình thang, hình tròn', subtopicCodes: ['hh_tam_giac_thang', 'hh_hinh_tron']),
        LessonItem(id: 'toan_b7', subjectCode: 'toan', lessonNumber: 7, chapterTitle: 'Chương 4: Thể tích & Hình khối', title: 'Bài 53-65: Đơn vị đo thể tích, Hình hộp chữ nhật & Lập phương', subtopicCodes: ['dl_the_tich_thoi_gian', 'hh_hinh_khoi']),
        LessonItem(id: 'toan_b8', subjectCode: 'toan', lessonNumber: 8, chapterTitle: 'Chương 5: Toán chuyển động đều', title: 'Bài 66-75: Vận tốc, Quãng đường, Thời gian (v, s, t)', subtopicCodes: ['lv_chuyen_dong']),
      ],
    ),

    // 2. TIẾNG ANH 5 (FAMILY AND FRIENDS NATIONAL EDITION)
    SubjectInfo(
      id: SubjectId.tiengAnh,
      code: 'tieng_anh',
      name: 'Tiếng Anh',
      bookTitle: 'Family and Friends 5 National Edition',
      color: Color(0xFF0D9488),
      icon: Icons.language_rounded,
      lessons: [
        LessonItem(id: 'en_u0', subjectCode: 'tieng_anh', lessonNumber: 1, chapterTitle: 'Starter', title: 'Starter: Back together! (Review & Past Simple)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u1', subjectCode: 'tieng_anh', lessonNumber: 2, chapterTitle: 'Unit 1', title: 'Unit 1: Jim’s day (Daily routines & Present Simple)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u2', subjectCode: 'tieng_anh', lessonNumber: 3, chapterTitle: 'Unit 2', title: 'Unit 2: Places to go! (Adverbs of frequency & Prepositions)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u3', subjectCode: 'tieng_anh', lessonNumber: 4, chapterTitle: 'Unit 3', title: 'Unit 3: Could you give me a melon, please? (Countable/Uncountable)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u4', subjectCode: 'tieng_anh', lessonNumber: 5, chapterTitle: 'Unit 4', title: 'Unit 4: Getting around (Past Simple with was/were & Transport)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u5', subjectCode: 'tieng_anh', lessonNumber: 6, chapterTitle: 'Unit 5', title: 'Unit 5: They had a long trip (Past Simple regular & irregular verbs)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u6', subjectCode: 'tieng_anh', lessonNumber: 7, chapterTitle: 'Unit 6', title: 'Unit 6: The Ancient Mayans (Past Simple questions & negatives)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u7', subjectCode: 'tieng_anh', lessonNumber: 8, chapterTitle: 'Unit 7', title: 'Unit 7: The dinosaur museum (Past Simple irregular verbs)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u8', subjectCode: 'tieng_anh', lessonNumber: 9, chapterTitle: 'Unit 8', title: 'Unit 8: Mountains high, oceans deep (Comparatives & Superlatives)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u9', subjectCode: 'tieng_anh', lessonNumber: 10, chapterTitle: 'Unit 9', title: 'Unit 9: In the park (Adverbs of manner)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u10', subjectCode: 'tieng_anh', lessonNumber: 11, chapterTitle: 'Unit 10', title: 'Unit 10: What’s the matter? (Health & should/shouldn’t)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u11', subjectCode: 'tieng_anh', lessonNumber: 12, chapterTitle: 'Unit 11', title: 'Unit 11: Will it really happen? (Future with will/won’t)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
        LessonItem(id: 'en_u12', subjectCode: 'tieng_anh', lessonNumber: 13, chapterTitle: 'Unit 12', title: 'Unit 12: Something new to watch! (Future with be going to)', subtopicCodes: ['en_vocab', 'en_grammar', 'en_listening']),
      ],
    ),

    // 3. KHOA HỌC 5 (CHÂN TRỜI SÁNG TẠO)
    SubjectInfo(
      id: SubjectId.khoaHoc,
      code: 'khoa_hoc',
      name: 'Khoa học',
      bookTitle: 'Khoa học 5 - Chân trời sáng tạo',
      color: Color(0xFF16A34A),
      icon: Icons.science_rounded,
      lessons: [
        LessonItem(id: 'kh_b1', subjectCode: 'khoa_hoc', lessonNumber: 1, chapterTitle: 'Chủ đề 1: Chất', title: 'Bài 1: Thành phần và vai trò của đất đối với cây trồng'),
        LessonItem(id: 'kh_b2', subjectCode: 'khoa_hoc', lessonNumber: 2, chapterTitle: 'Chủ đề 1: Chất', title: 'Bài 2: Ô nhiễm, xói mòn đất và bảo vệ môi trường đất'),
        LessonItem(id: 'kh_b3', subjectCode: 'khoa_hoc', lessonNumber: 3, chapterTitle: 'Chủ đề 1: Chất', title: 'Bài 3: Hỗn hợp và dung dịch'),
        LessonItem(id: 'kh_b4', subjectCode: 'khoa_hoc', lessonNumber: 4, chapterTitle: 'Chủ đề 1: Chất', title: 'Bài 4: Sự biến đổi của chất'),
        LessonItem(id: 'kh_b6', subjectCode: 'khoa_hoc', lessonNumber: 5, chapterTitle: 'Chủ đề 2: Năng lượng', title: 'Bài 6-8: Năng lượng chất đốt, mặt trời, gió và nước chảy'),
        LessonItem(id: 'kh_b9', subjectCode: 'khoa_hoc', lessonNumber: 6, chapterTitle: 'Chủ đề 2: Năng lượng', title: 'Bài 9-11: Năng lượng điện & Sử dụng điện an toàn, tiết kiệm'),
        LessonItem(id: 'kh_b13', subjectCode: 'khoa_hoc', lessonNumber: 7, chapterTitle: 'Chủ đề 3: Thực vật & Động vật', title: 'Bài 13-16: Sự sinh sản của thực vật có hoa và động vật'),
        LessonItem(id: 'kh_b18', subjectCode: 'khoa_hoc', lessonNumber: 8, chapterTitle: 'Chủ đề 4: Vi khuẩn', title: 'Bài 18-20: Vi khuẩn xung quanh chúng ta & Vi khuẩn gây bệnh'),
        LessonItem(id: 'kh_b22', subjectCode: 'khoa_hoc', lessonNumber: 9, chapterTitle: 'Chủ đề 5: Con người & Sức khỏe', title: 'Bài 22-26: Sự hình thành cơ thể người, Tuổi dậy thì & Chăm sóc sức khỏe'),
        LessonItem(id: 'kh_b28', subjectCode: 'khoa_hoc', lessonNumber: 10, chapterTitle: 'Chủ đề 6: Sinh vật & Môi trường', title: 'Bài 28-31: Chức năng của môi trường & Tác động của con người'),
      ],
    ),

    // 4. LỊCH SỬ VÀ ĐỊA LÝ 5 (CHÂN TRỜI SÁNG TẠO)
    SubjectInfo(
      id: SubjectId.lichSuDiaLy,
      code: 'lich_su_dia_ly',
      name: 'Lịch sử & Địa lý',
      bookTitle: 'Lịch sử và Địa lý 5 - Chân trời sáng tạo',
      color: Color(0xFFD97706),
      icon: Icons.public_rounded,
      lessons: [
        LessonItem(id: 'lsdl_b1', subjectCode: 'lich_su_dia_ly', lessonNumber: 1, chapterTitle: 'Chủ đề 1: Đất nước và con người Việt Nam', title: 'Bài 1: Vị trí địa lí, lãnh thổ, đơn vị hành chính, Quốc kì, Quốc huy, Quốc ca'),
        LessonItem(id: 'lsdl_b2', subjectCode: 'lich_su_dia_ly', lessonNumber: 2, chapterTitle: 'Chủ đề 1: Đất nước và con người Việt Nam', title: 'Bài 2-3: Thiên nhiên Việt Nam & Biển, đảo Việt Nam'),
        LessonItem(id: 'lsdl_b4', subjectCode: 'lich_su_dia_ly', lessonNumber: 3, chapterTitle: 'Chủ đề 1: Đất nước và con người Việt Nam', title: 'Bài 4: Dân cư và dân tộc ở Việt Nam'),
        LessonItem(id: 'lsdl_b5', subjectCode: 'lich_su_dia_ly', lessonNumber: 4, chapterTitle: 'Chủ đề 2: Những quốc gia đầu tiên', title: 'Bài 5-7: Nước Văn Lang, Âu Lạc, Vương quốc Phù Nam & Chăm-pa'),
        LessonItem(id: 'lsdl_b8', subjectCode: 'lich_su_dia_ly', lessonNumber: 5, chapterTitle: 'Chủ đề 3: Xây dựng và bảo vệ đất nước', title: 'Bài 8-11: Đấu tranh giành độc lập, Triều Lý, Trần, Hậu Lê'),
        LessonItem(id: 'lsdl_b12', subjectCode: 'lich_su_dia_ly', lessonNumber: 6, chapterTitle: 'Chủ đề 3: Xây dựng và bảo vệ đất nước', title: 'Bài 12-16: Triều Nguyễn, Cách mạng tháng Tám 1945, Chiến dịch Điện Biên Phủ'),
        LessonItem(id: 'lsdl_b17', subjectCode: 'lich_su_dia_ly', lessonNumber: 7, chapterTitle: 'Chủ đề 3: Xây dựng và bảo vệ đất nước', title: 'Bài 17-20: Giải phóng miền Nam 1975, Đổi mới & Văn minh sông Hồng'),
        LessonItem(id: 'lsdl_b21', subjectCode: 'lich_su_dia_ly', lessonNumber: 8, chapterTitle: 'Chủ đề 4-6: Các nước láng giềng & Thế giới', title: 'Bài 21-29: Trung Quốc, Lào, Cam-pu-chia, ASEAN & Các châu lục trên thế giới'),
      ],
    ),

    // 5. CÔNG NGHỆ 5 (CHÂN TRỜI SÁNG TẠO)
    SubjectInfo(
      id: SubjectId.congNghe,
      code: 'cong_nghe',
      name: 'Công nghệ',
      bookTitle: 'Công nghệ 5 - Chân trời sáng tạo',
      color: Color(0xFF7C3AED),
      icon: Icons.precision_manufacturing_rounded,
      lessons: [
        LessonItem(id: 'cn_b1', subjectCode: 'cong_nghe', lessonNumber: 1, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 1: Vai trò của công nghệ'),
        LessonItem(id: 'cn_b2', subjectCode: 'cong_nghe', lessonNumber: 2, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 2: Nhà sáng chế'),
        LessonItem(id: 'cn_b3', subjectCode: 'cong_nghe', lessonNumber: 3, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 3: Tìm hiểu thiết kế'),
        LessonItem(id: 'cn_b4', subjectCode: 'cong_nghe', lessonNumber: 4, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 4: Thiết kế sản phẩm'),
        LessonItem(id: 'cn_b5', subjectCode: 'cong_nghe', lessonNumber: 5, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 5: Sử dụng điện thoại'),
        LessonItem(id: 'cn_b6', subjectCode: 'cong_nghe', lessonNumber: 6, chapterTitle: 'Phần 1: Công nghệ và đời sống', title: 'Bài 6: Sử dụng tủ lạnh'),
        LessonItem(id: 'cn_b7', subjectCode: 'cong_nghe', lessonNumber: 7, chapterTitle: 'Phần 2: Thủ công kĩ thuật', title: 'Bài 7-8: Lắp ráp mô hình xe điện chạy bằng pin & máy phát điện gió'),
        LessonItem(id: 'cn_b9', subjectCode: 'cong_nghe', lessonNumber: 8, chapterTitle: 'Phần 2: Thủ công kĩ thuật', title: 'Bài 9-11: Mô hình điện mặt trời & Dự án lắp ghép mô hình'),
      ],
    ),
  ];

  static SubjectInfo getSubjectByCode(String code) {
    return allSubjects.firstWhere(
      (s) => s.code == code,
      orElse: () => allSubjects.first,
    );
  }

  static String getLessonTitle(String subjectCode, String lessonId) {
    final subj = getSubjectByCode(subjectCode);
    for (final l in subj.lessons) {
      if (l.id == lessonId) return l.title;
    }
    return lessonId;
  }

  static const String aiPromptTemplate = '''Hãy chuyển toàn bộ đề ôn tập / câu hỏi lớp 5 (Bộ sách Chân trời sáng tạo) tôi gửi thành định dạng JSON chuẩn dưới đây để nạp vào ứng dụng.
Yêu cầu:
1. Ghi đúng mã môn "subject_code" là một trong các giá trị: "toan", "tieng_anh", "khoa_hoc", "lich_su_dia_ly", "cong_nghe".
2. Ghi đúng "question_type" là một trong 5 loại:
   - "multiple_choice": Trắc nghiệm 4 đáp án A, B, C, D (điền mảng "options").
   - "true_false": Câu hỏi Đúng / Sai ("options": ["Đúng", "Sai"]).
   - "input": Tự luận điền từ / điền số ngắn ("options": []).
   - "sentence_order": Sắp xếp từ thành câu Tiếng Anh (điền mảng các từ bị xáo trộn vào "options", đáp án câu hoàn chỉnh vào "correct_answer").
   - "listening": Câu hỏi Luyện nghe Tiếng Anh (điền đoạn văn cần đọc tiếng Anh vào "audio_script", mảng phương án vào "options").
3. Viết lời giải thích chi tiết dễ hiểu vào trường "explanation". Chỉ trả về JSON thuần túy.

Mẫu JSON:
{
  "exam_title": "Đề ôn tập Tiếng Anh Unit 1 - 3",
  "subject_code": "tieng_anh",
  "lesson_id": "en_u3",
  "questions": [
    {
      "subject_code": "tieng_anh",
      "lesson_id": "en_u1",
      "question_type": "sentence_order",
      "question_text": "Sắp xếp các từ sau thành câu hoàn chỉnh:",
      "options": ["get", "I", "at", "up", "six", "o'clock."],
      "correct_answer": "I get up at six o'clock.",
      "explanation": "Cấu trúc thì hiện tại đơn nói về thói quen: Chủ ngữ (I) + Động từ (get up) + at + giờ."
    },
    {
      "subject_code": "tieng_anh",
      "lesson_id": "en_u2",
      "question_type": "listening",
      "question_text": "Nghe đoạn hội thoại và chọn nơi bạn Nam đi tới vào cuối tuần:",
      "audio_script": "Hello, I am Nam. On Saturdays, I always go to the library to read books.",
      "options": ["The library", "The swimming pool", "The shopping mall", "The movie theater"],
      "correct_answer": "The library",
      "explanation": "Trong bài nghe có câu: 'On Saturdays, I always go to the library' (Vào thứ Bảy, mình luôn đến thư viện)."
    }
  ]
}''';
}
