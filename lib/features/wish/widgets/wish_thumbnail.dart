import 'package:flutter/material.dart';

import '../../../models/wish_item.dart';

/// 상품 사진 자리. 아직 실제 사진을 가져오지 않으므로 아이콘으로 대신한다.
/// 링크만 저장된 상품은 링크 아이콘을 보여준다.
class WishThumbnail extends StatelessWidget {
  const WishThumbnail({super.key, required this.item, required this.size});

  final WishItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        item.isLinkOnly ? Icons.link : Icons.checkroom,
        size: size * 0.4,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
