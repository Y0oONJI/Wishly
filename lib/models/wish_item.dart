/// 상품이 어디에 있는지. (PRD: 핵심 상태와 보관 규칙)
enum WishStatus {
  /// 고민 중 · Active
  active,

  /// 보관함 · Archive
  archived,
}

/// 보관함에 들어간 이유. 직접 보관한 상품은 결과가 없다(null).
enum Decision {
  bought('구매했어요'),
  skipped('안 사기로 했어요');

  const Decision(this.label);
  final String label;
}

/// 저장한 상품 하나.
/// 링크만 저장된 경우가 있으므로 url 외의 정보는 모두 비어 있을 수 있다.
class WishItem {
  const WishItem({
    required this.id,
    required this.url,
    required this.savedAt,
    this.name,
    this.price,
    this.store,
    this.reason,
    this.status = WishStatus.active,
    this.decision,
  });

  final String id;
  final String url;
  final DateTime savedAt;
  final String? name;
  final int? price;
  final String? store;
  final String? reason;
  final WishStatus status;
  final Decision? decision;

  /// 정보를 못 가져와 링크만 있는 상품인지.
  bool get isLinkOnly => name == null;

  /// 목록에 보여줄 이름. 이름이 없으면 링크를 보여준다.
  String get displayName => name ?? url;

  WishItem copyWith({
    WishStatus? status,
    Decision? Function()? decision,
  }) {
    return WishItem(
      id: id,
      url: url,
      savedAt: savedAt,
      name: name,
      price: price,
      store: store,
      reason: reason,
      status: status ?? this.status,
      decision: decision != null ? decision() : this.decision,
    );
  }
}
