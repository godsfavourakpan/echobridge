import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'attendance/events_list_screen.dart';
import 'home/event_rsvp_screen.dart';
import 'home/home_screen.dart';
import 'notifications/notifications_screen.dart';

class CustomNavigationBar extends StatefulWidget {
  const CustomNavigationBar({super.key});

  @override
  CustomNavigationBarState createState() => CustomNavigationBarState();
}

class CustomNavigationBarState extends State<CustomNavigationBar> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 20, top: 10),
        decoration: BoxDecoration(
          color: AppColors.eventCardBackground,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _navItem(Icons.home_outlined, Icons.home, 0),
            _navItem(Icons.favorite_border_outlined, Icons.favorite, 1),
            _navItem(MaterialCommunityIcons.ticket_outline,
                MaterialCommunityIcons.ticket, 2),
            _navItem(MaterialCommunityIcons.bell_outline,
                MaterialCommunityIcons.bell, 3),
          ],
        ),
      ),
      body: _getSelectedWidget(_selectedIndex),
    );
  }

  Widget _navItem(IconData inactiveIcon, IconData activeIcon, int index) {
    bool isSelected = _selectedIndex == index;
    bool isHome = index == 0;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        color: Colors.transparent,
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected
              ? AppColors.iconSelectedColor
              : AppColors.iconUnselectedColor,
          size: isHome ? 36 : 32,
        ),
      ),
    );
  }

  Widget _getSelectedWidget(int index) {
    switch (index) {
      case 0:
        return HomeScreen();
      case 1:
        return FavoritesScreen();
      case 2:
        return EventsListScreen();
      case 3:
        return NotificationsScreen();
      default:
        return HomeScreen();
    }
  }
}
