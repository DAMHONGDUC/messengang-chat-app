import 'package:chat_app/core/widgets/user_avatar.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:chat_app/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:chat_app/features/home/presentation/screens/call_screen.dart';
import 'package:chat_app/features/home/presentation/screens/people_screen.dart';
import 'package:chat_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _titles = ['Messengang Chats', 'People', 'Calls', 'Profile'];

class HomeShellScreen extends ConsumerStatefulWidget {
  const HomeShellScreen({super.key});

  @override
  ConsumerState<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends ConsumerState<HomeShellScreen> {
  int _selectedIndex = 0;

  static const _screens = [
    ChatListScreen(),
    PeopleScreen(),
    CallScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        automaticallyImplyLeading: false,
      ),
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            activeIcon: Icon(Icons.message),
            label: 'Chats',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'People',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.call_outlined),
            activeIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          BottomNavigationBarItem(
            icon: UserAvatar(photoUrl: currentUser?.photoUrl, radius: 13),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
