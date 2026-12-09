import 'package:flutter/material.dart';

import '../notifications/notifications_screen.dart';

/// F1 친구 목록. 아직 빈 화면.
class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('친구'),
        actions: const [NotificationsButton()],
      ),
      body: const Center(child: Text('친구 화면은 나중에 만들어요')),
    );
  }
}
