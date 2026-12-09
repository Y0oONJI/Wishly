import 'package:flutter/material.dart';

/// M1 내 정보. 아직 빈 화면.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('내 정보')),
      body: const Center(child: Text('내 정보 화면은 나중에 만들어요')),
    );
  }
}
