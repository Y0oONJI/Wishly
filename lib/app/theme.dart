import 'package:flutter/material.dart';

/// 앱 전체의 색·글꼴·모양을 정하는 곳.
/// 디자인 시스템이 정해지면 이 파일만 바꾸면 앱 전체에 반영된다.
/// 화면 코드에서는 색을 직접 쓰지 말고 Theme.of(context)로 가져다 쓴다.
class AppTheme {
  AppTheme._();

  // 임시 메인 색. 디자인 시스템이 오면 교체한다.
  static const _seed = Color(0xFF6750A4);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
    useMaterial3: true,
  );
}
