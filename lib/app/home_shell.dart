import 'package:flutter/material.dart';

import '../data/wish_store.dart';
import '../features/friends/friends_screen.dart';
import '../features/me/me_screen.dart';
import '../features/wish/wish_list_screen.dart';

/// 하단 탭 3개(위시 / 친구 / 내 정보)를 가진 앱의 뼈대. (IA: 하단 탭)
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // 앱 전체가 같이 쓰는 위시 저장소. 여기서 한 번 만들어 아래 화면에 넘긴다.
  final _store = WishStore();
  int _tab = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: 탭을 바꿔도 각 탭의 스크롤 위치 등이 유지된다.
      body: IndexedStack(
        index: _tab,
        children: [
          WishListScreen(store: _store),
          const FriendsScreen(),
          const MeScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: '위시',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: '친구',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '내 정보',
          ),
        ],
      ),
    );
  }
}
