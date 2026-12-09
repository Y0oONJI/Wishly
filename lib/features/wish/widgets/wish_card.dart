import 'package:flutter/material.dart';

import '../../../app/format.dart';
import '../../../models/wish_item.dart';
import 'wish_thumbnail.dart';

/// 목록에 보이는 상품 카드 하나. 고민 중·보관함·친구 위시에서 같이 쓴다.
/// 디자인 시스템이 오면 카드 모양은 이 파일만 고치면 된다.
class WishCard extends StatelessWidget {
  const WishCard({super.key, required this.item, this.onTap});

  final WishItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // 판매처 · 가격 (있는 것만)
    final meta = [
      if (item.store != null) item.store!,
      if (item.price != null) formatPrice(item.price!),
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WishThumbnail(item: item, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(meta, style: theme.textTheme.bodyMedium),
                    ],
                    if (item.isLinkOnly) ...[
                      const SizedBox(height: 4),
                      Text(
                        '링크만 저장됨 · 정보를 채울 수 있어요',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          formatSavedAt(item.savedAt),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: muted),
                        ),
                        if (item.status == WishStatus.archived) ...[
                          const SizedBox(width: 8),
                          ArchiveLabel(decision: item.decision),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 보관함 상품의 결과 표시: 구매했어요 / 안 사기로 했어요 / 직접 보관
class ArchiveLabel extends StatelessWidget {
  const ArchiveLabel({super.key, required this.decision});

  final Decision? decision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        decision?.label ?? '직접 보관',
        style: theme.textTheme.labelSmall
            ?.copyWith(color: theme.colorScheme.onSecondaryContainer),
      ),
    );
  }
}
