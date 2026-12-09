import 'package:flutter/foundation.dart';

import '../models/wish_item.dart';

/// 위시 상품을 들고 있는 저장소.
/// 지금은 앱을 끄면 사라지는 가짜 데이터(메모리)다.
/// 나중에 기기 저장·서버 동기화로 바꿔도 화면 코드는 그대로 쓸 수 있게 이 클래스만 고친다.
///
/// React로 치면 전역 상태(store), Swift로 치면 ObservableObject와 비슷하다.
/// 값이 바뀌면 notifyListeners()로 화면에 알린다.
class WishStore extends ChangeNotifier {
  WishStore() : _items = _sampleItems();

  final List<WishItem> _items;

  /// 고민 중 상품. 최근 저장한 것이 위로.
  List<WishItem> get active => _sorted(WishStatus.active);

  /// 보관함 상품. 최근 저장한 것이 위로.
  List<WishItem> get archived => _sorted(WishStatus.archived);

  WishItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// 링크만으로 저장한다. (정보 자동 가져오기는 나중에 붙인다)
  void addLink(String url) {
    _items.add(WishItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      url: url,
      savedAt: DateTime.now(),
    ));
    notifyListeners();
  }

  /// 구매했어요 / 안 사기로 했어요 → 보관함으로.
  void decide(String id, Decision decision) {
    _update(id, (item) => item.copyWith(
          status: WishStatus.archived,
          decision: () => decision,
        ));
  }

  /// 결과 없이 직접 보관.
  void archive(String id) {
    _update(id, (item) => item.copyWith(
          status: WishStatus.archived,
          decision: () => null,
        ));
  }

  /// 보관함 → 다시 고민하기.
  void restore(String id) {
    _update(id, (item) => item.copyWith(
          status: WishStatus.active,
          decision: () => null,
        ));
  }

  void delete(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  List<WishItem> _sorted(WishStatus status) {
    final list = _items.where((item) => item.status == status).toList();
    list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  void _update(String id, WishItem Function(WishItem) change) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _items[index] = change(_items[index]);
    notifyListeners();
  }
}

List<WishItem> _sampleItems() {
  final now = DateTime.now();
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  return [
    WishItem(
      id: '1',
      url: 'https://example.com/products/wool-coat',
      name: '울 블렌드 싱글 코트',
      price: 289000,
      store: '29CM',
      reason: '겨울 출근용. 지금 코트가 너무 얇음',
      savedAt: daysAgo(1),
    ),
    WishItem(
      id: '2',
      url: 'https://example.com/products/knit',
      name: '캐시미어 라운드 니트',
      price: 129000,
      store: '무신사',
      savedAt: daysAgo(3),
    ),
    WishItem(
      id: '3',
      url: 'https://example.com/products/sneakers',
      name: '레더 스니커즈 화이트',
      price: 159000,
      store: 'W컨셉',
      reason: '비슷한 거 있는지 확인하기',
      savedAt: daysAgo(6),
    ),
    // 정보를 못 가져와 링크만 저장된 상품
    WishItem(
      id: '4',
      url: 'https://instagram.com/p/abc123',
      savedAt: daysAgo(8),
    ),
    WishItem(
      id: '5',
      url: 'https://example.com/products/bag',
      name: '미니 숄더백',
      price: 98000,
      store: '29CM',
      savedAt: daysAgo(14),
    ),
    // 보관함
    WishItem(
      id: '6',
      url: 'https://example.com/products/muffler',
      name: '체크 머플러',
      price: 45000,
      store: '무신사',
      savedAt: daysAgo(20),
      status: WishStatus.archived,
      decision: Decision.bought,
    ),
    WishItem(
      id: '7',
      url: 'https://example.com/products/boots',
      name: '첼시 부츠',
      price: 210000,
      store: 'W컨셉',
      savedAt: daysAgo(25),
      status: WishStatus.archived,
      decision: Decision.skipped,
    ),
    WishItem(
      id: '8',
      url: 'https://example.com/products/cap',
      name: '볼캡',
      price: 39000,
      store: '무신사',
      savedAt: daysAgo(30),
      status: WishStatus.archived,
    ),
  ];
}
