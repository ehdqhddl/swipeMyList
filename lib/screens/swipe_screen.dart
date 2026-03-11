import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/list_group.dart';
import '../providers/list_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/swipe_card_widget.dart';
import 'list_view_screen.dart';

class SwipeScreen extends StatefulWidget {
  final String groupId;

  const SwipeScreen({super.key, required this.groupId});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  late final ConfettiController _confettiController;
  bool _showAllDone = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _handleDone(ListProvider provider, String itemId) {
    final group = provider.getGroup(widget.groupId);
    final queue = group.swipeQueue;
    final isLast = queue.length == 1;

    provider.markDone(widget.groupId, itemId);

    if (isLast) {
      _confettiController.play();
      setState(() => _showAllDone = true);
      _strongVibration();
    }
  }

  Future<void> _strongVibration() async {
    for (int i = 0; i < 3; i++) {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 80));
    }
  }

  void _handlePending(ListProvider provider, String itemId) {
    provider.markPending(widget.groupId, itemId);
  }

  void _handleDelete(ListProvider provider, String itemId) {
    final group = provider.getGroup(widget.groupId);
    final queue = group.swipeQueue;
    final isLast = queue.length == 1;

    provider.deleteItem(widget.groupId, itemId);

    if (isLast) {
      setState(() => _showAllDone = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<ListProvider>(
      builder: (context, provider, _) {
        final group = provider.getGroup(widget.groupId);
        final queue = group.swipeQueue;

        final noItems = group.totalItems == 0;
        final allDone = queue.isEmpty && group.totalItems > 0;
        final hasPendingOnly = group.activeItems.isEmpty && group.pendingItems.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Text(group.emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    group.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.list_rounded),
                tooltip: l10n.listView,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ListViewScreen(groupId: widget.groupId),
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                onSelected: (value) {
                  if (value == 'reset') _confirmReset(context, provider, l10n);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        const Icon(Icons.refresh_rounded,
                            color: AppColors.swipeLeft),
                        const SizedBox(width: 12),
                        Text(l10n.reset),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Stack(
            children: [
              if (noItems)
                _emptyState(l10n)
              else if (hasPendingOnly)
                _roundCompleteState(context, provider, group, l10n)
              else if (allDone || _showAllDone)
                _allDoneState(context, provider, group, l10n)
              else
                _swipeState(context, provider, group, queue, l10n),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 40,
                  gravity: 0.2,
                  colors: const [
                    AppColors.swipeRight,
                    AppColors.swipeLeft,
                    AppColors.accent,
                    Colors.pink,
                    Colors.yellow,
                    Colors.blue,
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddItemSheet(context, provider),
            child: const Icon(Icons.add_rounded),
          ),
        );
      },
    );
  }

  Widget _swipeState(BuildContext context, ListProvider provider,
      ListGroup group, List<dynamic> queue, AppLocalizations l10n) {
    final currentItem = queue.first;
    final remaining = queue.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.progress(group.doneItems, group.totalItems),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(group.progress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.swipeRight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: group.progress,
                  minHeight: 6,
                  backgroundColor: AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.swipeRight),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
            child: Stack(
            alignment: Alignment.center,
            children: [
              if (queue.length >= 3)
                _shadowCard(offset: const Offset(0, -12), scale: 0.88),
              if (queue.length >= 2)
                _shadowCard(offset: const Offset(0, -6), scale: 0.94),
              SwipeCardWidget(
                key: ValueKey(currentItem.id),
                item: currentItem,
                remaining: remaining,
                onDone: () => _handleDone(provider, currentItem.id),
                onPending: () => _handlePending(provider, currentItem.id),
                onDelete: () => _handleDelete(provider, currentItem.id),
              ),
            ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _shadowCard({required Offset offset, required double scale}) {
    return Transform.translate(
      offset: offset,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: MediaQuery.of(context).size.width - 48,
          height: (MediaQuery.of(context).size.width - 48) * 1.2,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundCompleteState(BuildContext context, ListProvider provider,
      ListGroup group, AppLocalizations l10n) {
    final pendingCount = group.pendingItems.length;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.swipeLeft.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_bottom_rounded,
                size: 52,
                color: AppColors.swipeLeft,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.roundComplete,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.roundCompleteDesc(pendingCount),
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  provider.resetPending(widget.groupId);
                  setState(() => _showAllDone = false);
                },
                child: Text(l10n.showFromStart),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.divider,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.backToList),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _allDoneState(BuildContext context, ListProvider provider,
      ListGroup group, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 24),
            Text(
              l10n.congratulations,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.allItemsDone,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  provider.resetGroup(widget.groupId);
                  setState(() => _showAllDone = false);
                },
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.reset),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_rounded,
              size: 44,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noItems,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _confirmReset(
      BuildContext context, ListProvider provider, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.reset),
        content: Text(l10n.resetConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.resetGroup(widget.groupId);
              setState(() => _showAllDone = false);
            },
            child: Text(l10n.resetConfirmYes,
                style: const TextStyle(color: AppColors.swipeLeft)),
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
      builder: (ctx) => _AddItemSheet(groupId: widget.groupId),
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
    final l10n = AppLocalizations.of(context)!;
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
            Text(
              l10n.addItem,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: InputDecoration(hintText: l10n.itemNameHint),
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _add(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _add,
                child: Text(l10n.add),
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
