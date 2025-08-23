import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/saved_locations_screen.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

// Global key to access NavBar methods
final GlobalKey<_NavBarState> navBarKey = GlobalKey<_NavBarState>();

class _NavBarState extends State<NavBar> {
  final _pageController = PageController(initialPage: 0);
  final NotchBottomBarController _controller = NotchBottomBarController(index: 0);

  final List<Widget> _pages = const [
    HomeScreen(),
    SavedLocationsScreen(),
    ProfileScreen(),
  ];

  // Method to navigate to a specific tab
  void navigateToTab(int index) {
    if (index >= 0 && index < _pages.length) {
      _pageController.jumpToPage(index);
      _controller.jumpTo(index);
    }
  }

  // Method to navigate to Saved tab specifically
  void navigateToSaved() {
    navigateToTab(1); // Index 1 is the Saved tab
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: AnimatedNotchBottomBar(
          notchBottomBarController: _controller,
          color: colorScheme.surface,
          showLabel: true,
          notchColor: colorScheme.primary,
          removeMargins: false,
          bottomBarWidth: MediaQuery.of(context).size.width * 0.92,
          durationInMilliSeconds: 300,
                    kIconSize: 24,
          kBottomRadius: 24,
          bottomBarItems: [
            BottomBarItem(
              inActiveItem: Icon(
                Icons.home_outlined,
                color: colorScheme.onSurface.withOpacity(0.6),
                size: 24,
              ),
              activeItem: Icon(
                Icons.home_rounded,
                color: colorScheme.onPrimary,
                size: 24,
              ),
              itemLabel: 'Home',
            ),
            BottomBarItem(
              inActiveItem: Icon(
                Icons.bookmark_outline_rounded,
                color: colorScheme.onSurface.withOpacity(0.6),
                size: 24,
              ),
              activeItem: Icon(
                Icons.bookmark_rounded,
                color: colorScheme.onPrimary,
                size: 24,
              ),
              itemLabel: 'Saved',
            ),
            BottomBarItem(
              inActiveItem: Icon(
                Icons.person_outline_rounded,
                color: colorScheme.onSurface.withOpacity(0.6),
                size: 24,
              ),
              activeItem: Icon(
                Icons.person_rounded,
                color: colorScheme.onPrimary,
                size: 24,
              ),
              itemLabel: 'Profile',
            ),
          ],
          onTap: (index) {
            _pageController.jumpToPage(index);
          },
        ),
      ),
    );
  }
}