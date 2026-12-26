# Chatbot tư vấn lộ trình học tập

API giữ nguyên `chatbot.sendMessage(message, conversationId, clientRequestId)` và trả `conversationId`, `answer`. Sinh viên phải đăng nhập; backend lấy `Student` từ tài khoản, sau đó dùng `CurriculumVersion`, `Curriculum`, `AcademicProgressService` và `Prerequisite` để tính tư vấn. Hội thoại tiếp tục dùng `conversationId` và `clientRequestId` hiện có.

## Luồng xử lý

1. Chatbot viết lại câu hỏi tiếp nối bằng lịch sử hội thoại ngắn hiện có.
2. Câu hỏi về kết quả hoặc lộ trình cá nhân đi qua `AcademicAdvisoryService`. Câu hỏi tra cứu CTĐT chung tiếp tục đi qua RAG.
   Riêng câu hỏi về môn học trước, lớp còn chỗ, lý do không đăng ký được, danh sách môn chuyên ngành và các môn đang đăng ký được `StudentQuestionService` trả lời thẳng từ database, không qua LLM. Học phần đã bị trường hủy lớp cũng được nhắc ở câu trả lời về các môn đang đăng ký.
   Câu hỏi tổng tín chỉ còn thiếu hoặc đã tích lũy cũng được trả lời thẳng từ số backend tính. Khóa 2024 và 2025 tra cứu theo CTĐT 2023. Tra cứu dùng đúng CTĐT đã gán cho tài khoản; câu trả lời không nêu phiên bản hoặc năm hiệu lực của CTĐT. Câu hỏi không liên quan đến dữ liệu CTĐT nhận câu trả lời ngoài phạm vi cố định, không qua LLM.
3. Service chỉ tính từ phiên bản CTĐT đã công bố hoặc lưu trữ, điểm đã công bố và đăng ký chưa bị hủy. Môn đã đạt không được đề nghị học lại; môn đang học hoặc chờ điểm không được đề nghị thêm.
4. Môn bắt buộc được xếp theo thứ tự: học lại, còn thiếu từ kỳ trước, đúng kỳ, rồi học vượt khi sinh viên hỏi. Môn thiếu tiên quyết hoặc vượt giới hạn tín chỉ nằm trong danh sách bị chặn; hai môn cùng học kỳ trong CTĐT được xếp học song song. Khóa luận tốt nghiệp bị chặn cho tới khi đạt tiểu luận chuyên ngành và đủ 125 tín chỉ; hỏi "điều kiện làm khóa luận" được trả lời thẳng từ database. Kỳ sau trong kế hoạch nhiều kỳ có thể giả định các môn đã bố trí ở kỳ trước được hoàn thành.
5. Câu hỏi về điểm, bảng điểm, môn đã học xong hoặc môn rớt cũng đi qua `AcademicAdvisoryService`. Service lấy từng lượt học từ `Enrollment` (bỏ lượt hủy) và chỉ đưa điểm quá trình, cuối kỳ, tổng kết khi điểm đã công bố (`isOfficialResult`); lượt khác là `PENDING`. Prompt có thêm `gradeSummary` (đã đạt, rớt chưa học lại, rớt rồi học lại đạt, chờ điểm) và `gradeRecords`. Câu hỏi chỉ về điểm không kèm lộ trình. GPA tích lũy do `AcademicProgressService` tính trên thang 10, cùng thang với điểm từng môn: điểm tổng kết đã công bố, mỗi môn lấy điểm cao nhất, trung bình có trọng số tín chỉ, bỏ môn `countsTowardDegree = false` (GDTC, GDQP). LLM chỉ dùng giá trị `gpa` backend trả về.
6. Kết quả có cấu trúc được đưa cho Ollama để diễn đạt bằng tiếng Việt. LLM không được sửa trạng thái, mã lý do, môn học hoặc tín chỉ do backend tính.

7. Prompt cá nhân có `studentProfile` (MSSV, ngành, mã ngành, khoa, chuyên ngành, hệ, học kỳ CTĐT gần nhất/kế tiếp) và `registration` (trạng thái đợt đăng ký, học kỳ, đợt, giờ mở/đóng theo nhóm năm, đợt giảng dạy được sửa, học kỳ CTĐT tương ứng). Đợt đăng ký dùng chung `StudentRegistrationService.resolveRegistrationContext` với màn đăng ký.
8. Câu hỏi về môn/lớp đang mở hoặc đợt đăng ký (`đang mở`, `lớp nào`, `còn chỗ`, `đợt 1/2`, `khi nào đăng ký`...) luôn đi luồng cá nhân. Prompt có `openCourses`: mọi môn có lớp `OPEN` trong học kỳ đăng ký (lọc theo đợt giảng dạy được sửa ở đợt hiện tại, gồm cả môn ngoài CTĐT), kèm số lớp, chỗ trống và trạng thái của sinh viên với môn đó; hỏi môn cụ thể thì kèm chi tiết từng lớp, hỏi chung thì rút gọn tối đa 100 môn.

Giới hạn mặc định là 28 tín chỉ. Nếu xác định được học kỳ lịch kế tiếp, service dùng `maxCreditsPerTerm` của kỳ đó và bổ sung lớp `OPEN`, đợt học và số chỗ còn trống. Đây là thông tin tham khảo; chưa kiểm tra trùng lịch hoặc xác nhận quyền đăng ký tại thời điểm hỏi. Học kỳ CTĐT hiện tại tính theo năm nhập học và học kỳ lịch, không theo môn có học kỳ lớn nhất đã học. Kỳ CTĐT của sinh viên và kỳ lịch không được coi là cùng một mã.

## Mã lý do

`RETAKE_REQUIRED`, `OVERDUE_REQUIRED`, `REQUIRED_CURRENT_TERM`, `ADVANCE_ELIGIBLE`, `ALREADY_PASSED`, `ALREADY_ENROLLED`, `PREREQUISITE_NOT_MET`, `PREREQUISITE_UNKNOWN`, `CREDIT_LIMIT_EXCEEDED`, `INSUFFICIENT_DATA`.

## Dữ liệu chưa đủ

- Schema hiện chưa có định mức từng nhóm tự chọn; service không khẳng định nhóm tự chọn nào còn thiếu và không tự chọn môn tự chọn vào kế hoạch.
- `AcademicProgressService` chỉ xác nhận tín chỉ tích lũy và còn thiếu khi toàn bộ mục CTĐT là bắt buộc. Với CTĐT có tự chọn, các giá trị này là chưa xác định.
- `Prerequisite` chỉ lưu quan hệ tiên quyết; chưa có loại “môn học trước” riêng. Khi bảng tiên quyết trống, service cảnh báo về độ đầy đủ của dữ liệu.
- Chưa xác nhận trùng lịch, thời hạn đăng ký, điều kiện riêng của lớp hoặc khả năng tốt nghiệp sớm.

## Thử nghiệm thủ công

Dùng sinh viên mẫu `24110003` (dữ liệu đầy đủ) hoặc các tài khoản theo tình huống trong [docs/seed_data.md](smart_course_registration_chatbot_server/docs/seed_data.md).

Gửi lần lượt trong cùng `conversationId`:

1. `Tôi đã hoàn thành những môn nào?`
2. `Kỳ tiếp theo tôi nên học những môn nào?`
3. `Nếu tôi chỉ muốn học 18 tín chỉ thì sao?`
4. `Hãy lập lộ trình cho hai học kỳ tiếp theo.`
5. `Tại sao tôi chưa thể học môn Cơ sở dữ liệu?`

Để kiểm tra học lại và tiên quyết, dùng sinh viên có điểm `FAILED` đã công bố, một môn phụ thuộc trong `app_prerequisite`, rồi xác nhận môn trượt đứng đầu và môn phụ thuộc bị chặn. Sau khi một lượt học lại có điểm `PASSED` công bố, môn đó không được đề nghị học lại.

Kiểm tra tự động từ thư mục server: `dart test test/services/academic_advisory_service_test.dart test/services/ai/ai_service_test.dart test/services/ai/rag_service_test.dart`.

Không thay đổi protocol model hoặc database cho tính năng tư vấn này; không cần `serverpod generate` hoặc migration riêng.
