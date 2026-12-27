import 'package:smart_course_registration_chatbot_server/src/services/prerequisite_rules.dart';
import 'package:test/test.dart';

void main() {
  // 3 <- 2 <- 1 cùng học kỳ (song song); 4 cần đạt 9 trước.
  const rules = <int, List<PrerequisiteRule>>{
    2: [(courseId: 1, parallel: true)],
    3: [(courseId: 2, parallel: true)],
    4: [(courseId: 9, parallel: false)],
  };
  List<PrerequisiteRule> rulesOf(int id) => rules[id] ?? const [];

  test('a parallel prerequisite only has to be registered this term', () {
    Iterable<int> missing(int id, {Set<int> passed = const {}, current}) =>
        missingPrerequisites(
          rulesOf(id),
          passed: passed,
          current: current ?? const <int>{},
        ).map((r) => r.courseId);
    expect(missing(2), [1]);
    expect(missing(2, current: {1}), isEmpty);
    expect(missing(2, passed: {1}), isEmpty);
    expect(missing(4, current: {9}), [9]);
    expect(missing(4, passed: {9}), isEmpty);
  });

  test('parallel prerequisites come first, other courses keep their order', () {
    List<int> order(List<int> items) => parallelPrerequisitesFirst(
      items,
      courseIdOf: (id) => id,
      rulesOf: rulesOf,
    );
    expect(order([4, 3, 5, 1, 2]), [4, 1, 2, 3, 5]);
    expect(order([5, 4]), [5, 4]);
  });

  test('takeable courses follow the whole chain', () {
    Set<int> takeable(
      Set<int> planned, {
      Set<int> passed = const {},
      Set<int> current = const {},
    }) => takeableCourseIds(
      planned,
      rulesOf: rulesOf,
      passed: passed,
      current: current,
    );
    expect(takeable({1, 2, 3, 4}), {1, 2, 3});
    // Thiếu môn đầu chuỗi: các môn sau cũng chưa học được.
    expect(takeable({2, 3}), isEmpty);
    expect(takeable({2, 3}, passed: {1}), {2, 3});
    expect(takeable({2, 3}, current: {1}), {2, 3});
    // Đang học môn tiên quyết của kỳ trước thì chưa tính.
    expect(takeable({4}, current: {9}), isEmpty);
    expect(takeable({4}, passed: {9}), {4});
  });

  test('a declared cycle never counts as takeable', () {
    const cycle = <int, List<PrerequisiteRule>>{
      1: [(courseId: 2, parallel: true)],
      2: [(courseId: 1, parallel: true)],
    };
    expect(
      takeableCourseIds(
        {1, 2},
        rulesOf: (id) => cycle[id]!,
        passed: const {},
        current: const {},
      ),
      isEmpty,
    );
    expect(
      parallelPrerequisitesFirst(
        [1, 2],
        courseIdOf: (id) => id,
        rulesOf: (id) => cycle[id]!,
      ).toSet(),
      {1, 2},
    );
  });
}
