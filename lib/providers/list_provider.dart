import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/list_group.dart';
import '../models/list_item.dart';

class ListProvider extends ChangeNotifier {
  static const _storageKey = 'swipe_my_list_data';
  final _uuid = const Uuid();

  List<ListGroup> _groups = [];
  List<ListGroup> get groups => _groups;

  ListProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _groups = list
          .map((e) => ListGroup.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_groups.map((g) => g.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  // ── Group operations ─────────────────────────────────────────────────────

  void addGroup(String name, String emoji) {
    _groups.add(ListGroup(id: _uuid.v4(), name: name, emoji: emoji));
    notifyListeners();
    _save();
  }

  void updateGroup(String id, String name, String emoji) {
    final g = _groups.firstWhere((g) => g.id == id);
    g.name = name;
    g.emoji = emoji;
    notifyListeners();
    _save();
  }

  void deleteGroup(String id) {
    _groups.removeWhere((g) => g.id == id);
    notifyListeners();
    _save();
  }

  // ── Item operations ───────────────────────────────────────────────────────

  void addItem(String groupId, String name) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    g.items.add(ListItem(id: _uuid.v4(), name: name));
    notifyListeners();
    _save();
  }

  void deleteItem(String groupId, String itemId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    g.items.removeWhere((i) => i.id == itemId);
    notifyListeners();
    _save();
  }

  void markDone(String groupId, String itemId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    final item = g.items.firstWhere((i) => i.id == itemId);
    item.isDone = true;
    item.isPending = false;
    notifyListeners();
    _save();
  }

  void markPending(String groupId, String itemId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    final item = g.items.firstWhere((i) => i.id == itemId);
    item.isPending = true;
    item.isDone = false;
    notifyListeners();
    _save();
  }

  void resetGroup(String groupId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    g.resetAll();
    notifyListeners();
    _save();
  }

  void resetPending(String groupId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    for (final item in g.items) {
      if (item.isPending) item.isPending = false;
    }
    notifyListeners();
    _save();
  }

  void updateItemName(String groupId, String itemId, String newName) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    final item = g.items.firstWhere((i) => i.id == itemId);
    item.name = newName;
    notifyListeners();
    _save();
  }

  void toggleItemDone(String groupId, String itemId) {
    final g = _groups.firstWhere((g) => g.id == groupId);
    final item = g.items.firstWhere((i) => i.id == itemId);
    item.isDone = !item.isDone;
    item.isPending = false;
    notifyListeners();
    _save();
  }

  ListGroup getGroup(String id) => _groups.firstWhere((g) => g.id == id);
}
