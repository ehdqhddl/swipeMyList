// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '스와이프 마이 리스트';

  @override
  String get newList => '새 리스트';

  @override
  String get listName => '리스트 이름';

  @override
  String get listNameHint => '예: 도쿄 여행 짐싸기';

  @override
  String get emoji => '이모지';

  @override
  String get emojiHint => '예: ✈️';

  @override
  String get create => '만들기';

  @override
  String get cancel => '취소';

  @override
  String get delete => '삭제';

  @override
  String get reset => '전체 초기화';

  @override
  String get resetConfirm => '모든 항목을 미완료로 초기화할까요?';

  @override
  String get resetConfirmYes => '네, 초기화';

  @override
  String get addItem => '항목 추가';

  @override
  String get itemNameHint => '항목 이름...';

  @override
  String get add => '추가';

  @override
  String get swipeRight => '완료';

  @override
  String get swipeLeft => '나중에';

  @override
  String get swipeUp => '삭제';

  @override
  String get allDone => '모두 완료!';

  @override
  String get noItems => '항목이 없어요.\n+ 버튼을 눌러 추가해보세요.';

  @override
  String get noLists => '리스트가 없어요.\n+ 버튼을 눌러 첫 리스트를 만들어보세요.';

  @override
  String progress(int done, int total) {
    return '$done/$total 완료';
  }

  @override
  String get deleteListConfirm => '이 리스트를 삭제할까요?';

  @override
  String get deleteItemConfirm => '이 항목을 삭제할까요?';

  @override
  String get yes => '네';

  @override
  String get no => '아니요';

  @override
  String get listView => '목록 보기';

  @override
  String get swipeMode => '스와이프 모드';

  @override
  String get editList => '리스트 편집';

  @override
  String get save => '저장';

  @override
  String get congratulations => '축하해요! 🎉';

  @override
  String get allItemsDone => '모든 항목을 완료했어요!';

  @override
  String get pendingItems => '보류 항목은 뒤로 돌아가요';

  @override
  String get deleteListTitle => '리스트 삭제';

  @override
  String deleteListMessage(String name) {
    return '\"$name\"을(를) 삭제할까요?';
  }

  @override
  String remaining(int count) {
    return '$count개 남음';
  }

  @override
  String get pendingBadge => '보류';

  @override
  String get languageSettings => '언어 설정';

  @override
  String listCount(int count) {
    return '$count개의 리스트';
  }

  @override
  String get noListsYet => '첫 리스트를 만들어보세요';

  @override
  String get roundComplete => '한 바퀴 완료!';

  @override
  String roundCompleteDesc(int count) {
    return '$count개 항목이 아직 남아있어요.';
  }

  @override
  String get backToList => '목록으로 돌아가기';

  @override
  String get showFromStart => '처음부터 보기';
}
