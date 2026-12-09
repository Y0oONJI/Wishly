import 'package:flutter/material.dart';

import '../../data/wish_store.dart';

/// W2 상품 추가. 아래에서 올라오는 창에 링크를 붙여넣어 저장한다.
/// 지금은 링크만 저장한다. 상품 정보 자동 가져오기는 나중에 붙인다.
Future<void> showAddWishSheet(BuildContext context, WishStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // 키보드가 올라와도 입력창이 가려지지 않게
    showDragHandle: true,
    builder: (_) => _AddWishSheet(store: store),
  );
}

class _AddWishSheet extends StatefulWidget {
  const _AddWishSheet({required this.store});

  final WishStore store;

  @override
  State<_AddWishSheet> createState() => _AddWishSheetState();
}

class _AddWishSheetState extends State<_AddWishSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final url = _controller.text.trim();
    final uri = Uri.tryParse(url);
    final isValid = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;

    if (!isValid) {
      setState(() => _error = 'https://로 시작하는 상품 링크를 넣어주세요');
      return;
    }

    widget.store.addLink(url);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('저장했어요. 상품 정보는 나중에 채울 수 있어요')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('링크로 상품 추가', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: '상품 링크를 붙여넣으세요',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('저장')),
        ],
      ),
    );
  }
}
