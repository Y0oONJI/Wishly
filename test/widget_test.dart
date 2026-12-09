import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wishiy/app/format.dart';
import 'package:wishiy/main.dart';

void main() {
  testWidgets('구매했어요를 누르면 보관함으로 옮겨진다', (tester) async {
    await tester.pumpWidget(const WishiyApp());

    expect(find.text('고민 중 5'), findsOneWidget);
    expect(find.text('보관함 3'), findsOneWidget);

    await tester.tap(find.text('울 블렌드 싱글 코트'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('구매했어요'));
    await tester.pumpAndSettle();

    expect(find.text('고민 중 4'), findsOneWidget);
    expect(find.text('보관함 4'), findsOneWidget);
  });

  testWidgets('+ 버튼으로 링크를 추가하면 고민 중에 생긴다', (tester) async {
    await tester.pumpWidget(const WishiyApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // 잘못된 링크는 저장하지 않는다
    await tester.enterText(find.byType(TextField), '그냥 글자');
    await tester.tap(find.text('저장'));
    await tester.pump();
    expect(find.text('https://로 시작하는 상품 링크를 넣어주세요'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'https://example.com/new');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('고민 중 6'), findsOneWidget);
    expect(find.text('https://example.com/new'), findsOneWidget);
  });

  test('가격과 날짜 표시', () {
    expect(formatPrice(128000), '128,000원');
    expect(formatPrice(900), '900원');
    expect(formatPrice(1000000), '1,000,000원');

    final now = DateTime(2026, 12, 9, 10);
    expect(formatSavedAt(DateTime(2026, 12, 9, 1), now: now), '오늘 저장');
    expect(formatSavedAt(DateTime(2026, 12, 6), now: now), '3일 전 저장');
    expect(formatSavedAt(DateTime(2026, 11, 2), now: now), '11월 2일 저장');
  });
}
