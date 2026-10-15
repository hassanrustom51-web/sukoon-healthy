import 'package:flutter/material.dart';

import '../../theme/theme_notifier.dart';
import 'home_tab.dart';
import 'chat_tab.dart';
import 'booking_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  OverlayEntry? activeTooltip;

  @override
  void dispose() {
    activeTooltip?.remove();
    activeTooltip = null;
    super.dispose();
  }

  void _goToProfile() {
    _hideTooltip();
    setState(() => currentIndex = 3);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, _) {
        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              setState(() => currentIndex = 0);
            }
          },
          child: Scaffold(
            // الخلفية تجي من الثيم في main.dart
            body: _buildCurrentScreen(themeMode),
            bottomNavigationBar: _buildBottomNavigation(),
          ),
        );
      },
    );
  }

  Widget _buildCurrentScreen(ThemeMode themeMode) {
    switch (currentIndex) {
      case 0:
        return HomeTab(onProfileTap: _goToProfile);

      case 1:
        return const ChatTab();

      case 2:
        return BookingTab();

      case 3:
        return ProfileTab(
          isDarkMode: themeMode == ThemeMode.dark,
          onThemeChanged: () {
            themeNotifier.value = themeNotifier.value == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark;
          },
        );

      default:
        return HomeTab(onProfileTap: _goToProfile);
    }
  }

  Widget _buildBottomNavigation() {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        height: 86,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(icon: Icons.home_rounded, label: 'الرئيسية', index: 0),
            _navItem(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'الشات',
              index: 1,
            ),
            _navItem(
              icon: Icons.calendar_today_rounded,
              label: 'الجلسة',
              index: 2,
            ),
            _navItem(
              icon: Icons.person_outline_rounded,
              label: 'حسابي',
              index: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        _hideTooltip();
        setState(() {
          currentIndex = index;
        });
      },
      onLongPressStart: (details) {
        _showTooltip(label: label, position: details.globalPosition);
      },
      onLongPressEnd: (_) {
        _hideTooltip();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: isSelected ? 94 : 62,
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: Icon(
                icon,
                size: 27,
                color: isSelected
                    ? scheme.primary
                    : scheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: isSelected ? 1.0 : 0.0,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTooltip({required String label, required Offset position}) {
    _hideTooltip();

    final overlay = Overlay.of(context);
    final scheme = Theme.of(context).colorScheme;

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: position.dx - 45,
          top: position.dy - 65,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    activeTooltip = entry;
  }

  void _hideTooltip() {
    activeTooltip?.remove();
    activeTooltip = null;
  }
}
