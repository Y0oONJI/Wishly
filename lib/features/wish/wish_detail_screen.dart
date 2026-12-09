import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../data/wish_store.dart';
import '../../models/wish_item.dart';
import 'widgets/wish_card.dart';
import 'widgets/wish_thumbnail.dart';

/// W3 상품 상세. 고민 중이면 판단 버튼, 보관함이면 다시 고민하기를 보여준다.
class WishDetailScreen extends StatelessWidget {
  const WishDetailScreen({
    super.key,
    required this.store,
    required this.itemId,
  });

  final WishStore store;
  final String itemId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final item = store.byId(itemId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('삭제된 상품이에요')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            actions: [_MoreMenu(store: store, item: item)],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: WishThumbnail(item: item, size: 200)),
              const SizedBox(height: 16),
              _Info(item: item),
              const SizedBox(height: 24),
              _Reason(item: item),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: item.status == WishStatus.active
                  ? _DecisionButtons(store: store, item: item)
                  : FilledButton.tonal(
                      onPressed: () {
                        store.restore(item.id);
                        _closeWithMessage(context, '고민 중으로 옮겼어요');
                      },
                      child: const Text('다시 고민하기'),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.item});

  final WishItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.status == WishStatus.archived) ...[
          ArchiveLabel(decision: item.decision),
          const SizedBox(height: 8),
        ],
        if (item.store != null)
          Text(item.store!,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
        Text(item.name ?? '상품 정보가 아직 없어요',
            style: theme.textTheme.titleLarge),
        if (item.price != null) ...[
          const SizedBox(height: 4),
          Text(formatPrice(item.price!), style: theme.textTheme.titleMedium),
        ],
        const SizedBox(height: 8),
        Text(formatSavedAt(item.savedAt),
            style: theme.textTheme.bodySmall?.copyWith(color: muted)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.open_in_new, size: 18),
          label: const Text('원래 쇼핑몰에서 보기'),
          // 링크 열기는 다음 단계에서 붙인다.
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('나중에 연결돼요: ${item.url}')),
          ),
        ),
      ],
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason({required this.item});

  final WishItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('저장한 이유', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          item.reason ?? '아직 적지 않았어요',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: item.reason == null
                ? theme.colorScheme.onSurfaceVariant
                : null,
          ),
        ),
      ],
    );
  }
}

/// 구매했어요 / 안 사기로 했어요 / 더 고민할래요
class _DecisionButtons extends StatelessWidget {
  const _DecisionButtons({required this.store, required this.item});

  final WishStore store;
  final WishItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () {
                  store.decide(item.id, Decision.bought);
                  _closeWithMessage(context, '구매했어요 · 보관함으로 옮겼어요');
                },
                child: Text(Decision.bought.label),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonal(
                onPressed: () {
                  store.decide(item.id, Decision.skipped);
                  _closeWithMessage(context, '안 사기로 했어요 · 보관함으로 옮겼어요');
                },
                child: Text(Decision.skipped.label),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          // 더 고민할래요: 고민 중 상태를 그대로 둔다. (재검토 시점 설정은 나중에)
          onPressed: () => _closeWithMessage(context, '고민 중으로 남겨둘게요'),
          child: const Text('더 고민할래요'),
        ),
      ],
    );
  }
}

/// 오른쪽 위 ⋮ 메뉴: 보관하기(고민 중일 때) · 삭제
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.store, required this.item});

  final WishStore store;
  final WishItem item;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'archive') {
          store.archive(item.id);
          _closeWithMessage(context, '보관함으로 옮겼어요');
        } else if (value == 'delete') {
          final ok = await _confirmDelete(context);
          if (ok && context.mounted) {
            _closeWithMessage(context, '삭제했어요');
            store.delete(item.id);
          }
        }
      },
      itemBuilder: (_) => [
        if (item.status == WishStatus.active)
          const PopupMenuItem(value: 'archive', child: Text('보관하기')),
        const PopupMenuItem(value: 'delete', child: Text('삭제')),
      ],
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('삭제할까요?'),
        content: const Text('보관과 달리 삭제하면 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// 상세 화면을 닫고 목록 화면 아래쪽에 안내 문구를 띄운다.
void _closeWithMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  Navigator.of(context).pop();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
