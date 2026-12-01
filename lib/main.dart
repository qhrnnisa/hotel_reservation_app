import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';
import 'signup_page.dart';
import 'login_page.dart';
import 'dashboard_page.dart';
import 'room_list_page.dart';

void main() {
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blush & Bloom Hotel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // Soft pink sparkles floating up over every page
      builder: (context, child) => Stack(
        alignment: Alignment.topLeft,
        children: [
          child!,
          const Positioned.fill(
            child: SparkleOverlay(
              count: 26,
              color: AppColors.pink,
              maxSize: 8,
              drift: true,
              maxOpacity: 0.55,
              seed: 11,
            ),
          ),
        ],
      ),
      // Navigation between the four pages
      initialRoute: '/signup',
      routes: {
        '/signup': (context) => const SignupPage(),
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/rooms': (context) => const RoomListPage(),
      },
    );
  }
}
