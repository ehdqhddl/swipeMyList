// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SwipeMyList';

  @override
  String get newList => 'New List';

  @override
  String get listName => 'List Name';

  @override
  String get listNameHint => 'e.g. Tokyo Trip Packing';

  @override
  String get emoji => 'Emoji';

  @override
  String get emojiHint => 'e.g. ✈️';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get reset => 'Reset All';

  @override
  String get resetConfirm => 'Reset all items to unchecked?';

  @override
  String get resetConfirmYes => 'Yes, Reset';

  @override
  String get addItem => 'Add Item';

  @override
  String get itemNameHint => 'Item name...';

  @override
  String get add => 'Add';

  @override
  String get swipeRight => 'Done';

  @override
  String get swipeLeft => 'Later';

  @override
  String get swipeUp => 'Delete';

  @override
  String get allDone => 'All Done!';

  @override
  String get noItems => 'No items yet.\nTap + to add items.';

  @override
  String get noLists => 'No lists yet.\nTap + to create your first list.';

  @override
  String progress(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get deleteListConfirm => 'Delete this list?';

  @override
  String get deleteItemConfirm => 'Delete this item?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get listView => 'List View';

  @override
  String get swipeMode => 'Swipe Mode';

  @override
  String get editList => 'Edit List';

  @override
  String get save => 'Save';

  @override
  String get congratulations => 'Congratulations! 🎉';

  @override
  String get allItemsDone => 'All items completed!';

  @override
  String get pendingItems => 'Pending items will return to the end';

  @override
  String get deleteListTitle => 'Delete List';

  @override
  String deleteListMessage(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String remaining(int count) {
    return '$count left';
  }

  @override
  String get pendingBadge => 'Pending';

  @override
  String get languageSettings => 'Language';

  @override
  String listCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lists',
      one: 'list',
    );
    return '$count $_temp0';
  }

  @override
  String get noListsYet => 'Create your first list';

  @override
  String get roundComplete => 'Round Complete!';

  @override
  String roundCompleteDesc(int count) {
    return '$count items are still pending.';
  }

  @override
  String get backToList => 'Back to List';

  @override
  String get showFromStart => 'Show from Beginning';
}
