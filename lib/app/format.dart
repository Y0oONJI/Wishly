// 화면에 보여줄 글자 모양을 만드는 작은 도우미들.

/// 128000 → "128,000원"
String formatPrice(int price) {
  final digits = price.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '$buffer원';
}

/// 저장한 날짜 → "오늘 저장", "3일 전 저장", "11월 2일 저장"
String formatSavedAt(DateTime savedAt, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days = DateTime(today.year, today.month, today.day)
      .difference(DateTime(savedAt.year, savedAt.month, savedAt.day))
      .inDays;
  if (days <= 0) return '오늘 저장';
  if (days < 7) return '$days일 전 저장';
  return '${savedAt.month}월 ${savedAt.day}일 저장';
}
