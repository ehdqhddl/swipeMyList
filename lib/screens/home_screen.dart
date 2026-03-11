import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/list_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/circular_progress_widget.dart';
import 'swipe_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SwipeMyList'),
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded),
            onPressed: () => _showLanguageDialog(context),
            tooltip: '언어 설정',
          ),
        ],
      ),
      body: Consumer<ListProvider>(
        builder: (context, provider, _) {
          final groups = provider.groups;
          if (groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📋', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    '리스트가 없어요.\n+ 버튼을 눌러 첫 리스트를 만들어보세요.',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return _GroupCard(
                key: ValueKey(group.id),
                groupId: group.id,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          '새 리스트',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('언어 / Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('한국어'),
              trailing: const Text('🇰🇷'),
              onTap: () => Navigator.pop(ctx),
            ),
            ListTile(
              title: const Text('English'),
              trailing: const Text('🇺🇸'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CreateGroupSheet(),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final String groupId;

  const _GroupCard({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ListProvider>(
      builder: (context, provider, _) {
        final group = provider.groups.firstWhere((g) => g.id == groupId);
        return Dismissible(
          key: ValueKey('dismiss_${group.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.swipeUp,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: const Text('리스트 삭제'),
                content: Text('"${group.name}"을(를) 삭제할까요?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('아니요')),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('삭제',
                          style: TextStyle(color: AppColors.swipeUp))),
                ],
              ),
            );
          },
          onDismissed: (_) {
            provider.deleteGroup(group.id);
          },
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SwipeScreen(groupId: group.id),
                ),
              );
            },
            onLongPress: () => _showEditSheet(context, group.id),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Emoji
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        group.emoji,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Name & progress text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${group.doneItems}/${group.totalItems} 완료',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Circular progress
                  CircularProgressWidget(
                    done: group.doneItems,
                    total: group.totalItems,
                    size: 48,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditSheet(BuildContext context, String groupId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EditGroupSheet(groupId: groupId),
    );
  }
}

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _nameController = TextEditingController();
  final _emojiController = TextEditingController(text: '📝');

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetScaffold(
      title: '새 리스트 만들기',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 70,
                child: TextField(
                  controller: _emojiController,
                  decoration: const InputDecoration(labelText: '이모지'),
                  style: const TextStyle(fontSize: 24),
                  textAlign: TextAlign.center,
                  maxLength: 2,
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '리스트 이름',
                    hintText: '예: 도쿄 여행 짐싸기',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  autofocus: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Quick emoji presets
          Wrap(
            spacing: 8,
            children: ['✈️', '🛒', '💪', '📚', '🏕️', '🎮', '💊', '🏖️']
                .map((e) => GestureDetector(
                      onTap: () =>
                          setState(() => _emojiController.text = e),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _emojiController.text == e
                              ? AppColors.accent.withValues(alpha: 0.15)
                              : AppColors.divider,
                          borderRadius: BorderRadius.circular(12),
                          border: _emojiController.text == e
                              ? Border.all(color: AppColors.accent, width: 2)
                              : null,
                        ),
                        child: Center(
                            child: Text(e,
                                style: const TextStyle(fontSize: 22))),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _create,
              child: const Text('만들기'),
            ),
          ),
        ],
      ),
    );
  }

  void _create() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    context
        .read<ListProvider>()
        .addGroup(name, _emojiController.text.trim().isEmpty ? '📝' : _emojiController.text.trim());
    Navigator.pop(context);
  }
}

class _EditGroupSheet extends StatefulWidget {
  final String groupId;
  const _EditGroupSheet({required this.groupId});

  @override
  State<_EditGroupSheet> createState() => _EditGroupSheetState();
}

class _EditGroupSheetState extends State<_EditGroupSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emojiController;

  @override
  void initState() {
    super.initState();
    final group = context.read<ListProvider>().getGroup(widget.groupId);
    _nameController = TextEditingController(text: group.name);
    _emojiController = TextEditingController(text: group.emoji);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetScaffold(
      title: '리스트 편집',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 70,
                child: TextField(
                  controller: _emojiController,
                  decoration: const InputDecoration(labelText: '이모지'),
                  style: const TextStyle(fontSize: 24),
                  textAlign: TextAlign.center,
                  maxLength: 2,
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: '리스트 이름'),
                  autofocus: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('저장'),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    context.read<ListProvider>().updateGroup(
          widget.groupId,
          name,
          _emojiController.text.trim().isEmpty ? '📝' : _emojiController.text.trim(),
        );
    Navigator.pop(context);
  }
}

class _BottomSheetScaffold extends StatelessWidget {
  final String title;
  final Widget child;

  const _BottomSheetScaffold({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
            Text(title,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}
