import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../domain/notice.dart';

extension NoticeCategoryUi on NoticeCategory {
  String get labelKey => switch (this) {
    NoticeCategory.exams => LocaleKeys.notices_category_exams,
    NoticeCategory.classes => LocaleKeys.notices_category_classes,
    NoticeCategory.general => LocaleKeys.notices_category_general,
  };

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };
}
