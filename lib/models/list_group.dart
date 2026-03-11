import 'list_item.dart';

class ListGroup {
  final String id;
  String name;
  String emoji;
  List<ListItem> items;

  ListGroup({
    required this.id,
    required this.name,
    required this.emoji,
    List<ListItem>? items,
  }) : items = items ?? [];

  int get totalItems => items.length;
  int get doneItems => items.where((i) => i.isDone).length;
  double get progress => totalItems == 0 ? 0 : doneItems / totalItems;

  List<ListItem> get activeItems =>
      items.where((i) => !i.isDone && !i.isPending).toList();
  List<ListItem> get pendingItems =>
      items.where((i) => i.isPending).toList();
  List<ListItem> get doneItemsList => items.where((i) => i.isDone).toList();

  /// Returns items in swipe order: active first, then pending
  List<ListItem> get swipeQueue => [...activeItems, ...pendingItems];

  void resetAll() {
    for (final item in items) {
      item.isDone = false;
      item.isPending = false;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory ListGroup.fromJson(Map<String, dynamic> json) => ListGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String? ?? '📝',
        items: (json['items'] as List<dynamic>?)
                ?.map((i) => ListItem.fromJson(i as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
