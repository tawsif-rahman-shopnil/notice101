import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/domain/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notices_view_controller.dart';

import '../fake_notices_repository.dart';

void main() {
  final notices = [
    buildNotice('exam-unread', category: NoticeCategory.exams),
    buildNotice('exam-read', isRead: true, category: NoticeCategory.exams),
    buildNotice('class-unread', category: NoticeCategory.classes),
  ];
  List<String> ids(NoticesViewState view) =>
      applyNoticeFilters(notices, view).map((n) => n.id).toList();

  test('All shows everything', () {
    expect(ids(const NoticesViewState()), hasLength(3));
  });

  test('Unread hides read notices', () {
    expect(ids(const NoticesViewState(readFilter: ReadFilter.unread)), [
      'exam-unread',
      'class-unread',
    ]);
  });

  test('Unread and a category combine', () {
    expect(
      ids(
        const NoticesViewState(
          readFilter: ReadFilter.unread,
          category: NoticeCategory.exams,
        ),
      ),
      ['exam-unread'],
    );
  });

  test('a notice opened in the Unread view stays until the filter changes', () {
    expect(
      ids(
        const NoticesViewState(
          readFilter: ReadFilter.unread,
          keepVisible: {'exam-read'},
        ),
      ),
      contains('exam-read'),
    );
  });
}
