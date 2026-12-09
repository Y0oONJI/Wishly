import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/home_shell.dart';
import 'app/theme.dart';

void main() {
  // 개발 중에만 휴대폰 틀(목업)로 보여준다. 출시 빌드에서는 꺼진다.
  DevicePreview.enable(enabled: kDebugMode);
  // 어떤 기종 틀로 볼지. 다른 기종은 DevicePresets. 뒤에 점 찍으면 목록이 나온다.
  DevicePreview.maybeController?.applyPreset(DevicePresets.iPhone16Pro);
  runApp(const WishiyApp());
}

class WishiyApp extends StatelessWidget {
  const WishiyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wishiy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeShell(),
    );
  }
}
