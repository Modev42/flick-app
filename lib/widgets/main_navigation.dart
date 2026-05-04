import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/app_colors.dart';
import '../screens/home/home_screen.dart';
import '../screens/discover/discover_screen.dart';
import '../screens/send/send_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../services/firestore_service.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  final List<Widget> _screens = [
    const HomeScreen(),
    const DiscoverScreen(),
    const SendScreen(),
    const NotificationsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        color: AppColors.card,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 0.5, thickness: 0.5, color: AppColors.border),
            SizedBox(
              height: 60,
              child: Row(
                children: [
                  _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Ana Sayfa'),
                  _navItem(1, Icons.explore_rounded, Icons.explore_outlined, 'Keşfet'),
                  _centerBtn(),
                  _notifNavItem(),
                  _navItem(4, Icons.person_rounded, Icons.person_outlined, 'Profil'),
                ],
              ),
            ),
            SizedBox(height: bottomPad),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : inactiveIcon,
              color: isActive ? AppColors.primary : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notifNavItem() {
    final isActive = _currentIndex == 3;
    if (_uid == null) {
      return _navItem(3, Icons.notifications_rounded, Icons.notifications_outlined, 'Bildirimler');
    }
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = 3),
        behavior: HitTestBehavior.opaque,
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirestoreService.getNotifications(_uid!),
          builder: (context, snapshot) {
            final unreadCount = (snapshot.data ?? []).where((n) => n['isRead'] == false).length;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(clipBehavior: Clip.none, children: [
                  Icon(
                    isActive ? Icons.notifications_rounded : Icons.notifications_outlined,
                    color: isActive ? AppColors.primary : AppColors.textMuted,
                    size: 24,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: -3, right: -6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.card, width: 1.5),
                        ),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800, height: 1),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 2),
                Text('Bildirimler',
                  style: TextStyle(fontSize: 9,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    color: isActive ? AppColors.primary : AppColors.textMuted)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _centerBtn() {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = 2),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}