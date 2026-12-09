import 'package:flutter/material.dart';

import '../../data/wish_store.dart';
import '../../models/wish_item.dart';
import '../notifications/notifications_screen.dart';
import 'add_wish_sheet.dart';
import 'widgets/wish_card.dart';
import 'wish_detail_screen.dart';

/// W1 위시 목록. 위쪽에서 [고민 중 | 보관함]을 전환한다.
class WishListScreen extends StatefulWidget {
  const WishListScreen({super.key, required this.store});

  final WishStore store;

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {
  WishStatus _view = WishStatus.active;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('위시'),
        actions: const [NotificationsButton()],
      ),
      // ListenableBuilder: store 값이 바뀌면 이 안쪽만 다시 그린다.
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final active = widget.store.active;
          final archived = widget.store.archived;
          final items = _view == WishStatus.active ? active : archived;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<WishStatus>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: WishStatus.active,
                        label: Text('고민 중 ${active.length}'),
                      ),
                      ButtonSegment(
                        value: WishStatus.archived,
                        label: Text('보관함 ${archived.length}'),
                      ),
                    ],
                    selected: {_view},
                    onSelectionChanged: (selected) =>
                        setState(() => _view = selected.first),
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? _EmptyView(view: _view)
                    : ListView.separated(
                        // 아래쪽 여백: + 버튼에 마지막 카드가 가리지 않게
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return WishCard(
                            item: item,
                            onTap: () => _openDetail(item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: '링크로 상품 추가',
        onPressed: () => showAddWishSheet(context, widget.store),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openDetail(WishItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WishDetailScreen(store: widget.store, itemId: item.id),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.view});

  final WishStatus view;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = view == WishStatus.active
        ? '고민 중인 상품이 없어요\n쇼핑앱에서 공유하거나 + 버튼으로 링크를 넣어보세요'
        : '보관함이 비어 있어요\n구매하거나 안 사기로 한 상품이 여기 모여요';
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
