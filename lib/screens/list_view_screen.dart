import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/list_provider.dart';
import '../theme/app_colors.dart';

class ListViewScreen extends StatelessWidget {
  final String groupId;

  const ListViewScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ListProvider>(
      builder: (context, provider, _) {
        final group = provider.getGroup(groupId);
        final items = group.items;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Text(group.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(group.name, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                onSelected: (value) {
                  if (value == 'reset') _confirmReset(context, provider);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        Icon(Icons.refresh_rounded, color: AppColors.swipeLeft),
                        SizedBox(width: 12),
                        Text('전체 초기화'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text('📭', style: TextStyle(fontSize: 64)),
                      SizedBox(height: 16),
                      Text(
                        '항목이 없어요.\n+ 버튼을 눌러 추가해보세요.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  itemCount: items.length,
                  onReorder: (oldIndex, newIndex) {
                    // Simple reorder (not persisted for simplicity)
                  },
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: ValueKey(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.swipeUp,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete_rounded,
                            color: Colors.white, size: 24),
                      ),
                      onDismissed: (_) {
                        provider.deleteItem(groupId, item.id);
                      },
                      child: Container(
                        key: ValueKey('item_${item.id}'),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          leading: GestureDetector(
                            onTap: () {
                              provider.toggleItemDone(groupId, item.id);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: item.isDone
                                    ? AppColors.swipeRight
                                    : Colors.transparent,
                                border: Border.all(
                                  color: item.isDone
                                      ? AppColors.swipeRight
                                      : AppColors.textSecondary,
                                  width: 2,
                                ),
                              ),
                              child: item.isDone
                                  ? const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 16)
                                  : null,
                            ),
                          ),
                          title: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: item.isDone
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              decoration: item.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: item.isPending
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.swipeLeft.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    '보류',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.swipeLeft,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddItemSheet(context, provider),
            child: const Icon(Icons.add_rounded),
          ),
        );
      },
    );
  }

  void _confirmReset(BuildContext context, ListProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('전체 초기화'),
        content: const Text('모든 항목을 미완료로 초기화할까요?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.resetGroup(groupId);
            },
            child: const Text('네, 초기화',
                style: TextStyle(color: AppColors.swipeLeft)),
          ),
        ],
      ),
    );
  }

  void _showAddItemSheet(BuildContext context, ListProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddItemSheet(groupId: groupId),
    );
  }
}

class _AddItemSheet extends StatefulWidget {
  final String groupId;
  const _AddItemSheet({required this.groupId});

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('항목 추가',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: '항목 이름...'),
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _add(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _add,
                child: const Text('추가'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    context.read<ListProvider>().addItem(widget.groupId, name);
    _controller.clear();
    Navigator.pop(context);
  }
}
