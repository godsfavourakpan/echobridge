import 'package:echobridge/onboarding_screen.dart';
import 'package:echobridge/screens/admin_panel_screen.dart';
import 'package:echobridge/screens/admin_reported_found_items.dart';
import 'package:echobridge/screens/admin_reported_items.dart';
import 'package:echobridge/screens/auth_screens/login_screen.dart';
import 'package:echobridge/screens/auth_screens/registration_screen.dart';
import 'package:echobridge/screens/claim_requests_screen.dart';
import 'package:echobridge/screens/favorites_screen.dart';
import 'package:echobridge/screens/found_screen.dart';
import 'package:echobridge/screens/lost_screen.dart';
import 'package:echobridge/screens/notifications_screen.dart';
import 'package:echobridge/screens/pending_approvals_screen.dart';
import 'package:echobridge/screens/profile_screen.dart';
import 'package:echobridge/screens/resolved_items_screen.dart';
import 'package:echobridge/screens/user_home.dart';
import 'package:echobridge/screens/user_reported_found_screen.dart';
import 'package:echobridge/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Management',
      home: OnboardingScreen(),
      routes: {
        WelcomeScreen.id: (context) => WelcomeScreen(),
        LostScreen.id: (context) => LostScreen(),
        FoundScreen.id: (context) => FoundScreen(),
        AdminPanelScreen.id: (context) => AdminPanelScreen(),
        AdminReportedItems.id: (context) => AdminReportedItems(),
        AdminReportedFoundItems.id: (context) => AdminReportedFoundItems(),
        ResolvedItemsScreen.id: (context) => ResolvedItemsScreen(),
        UserHome.id: (context) => UserHome(),
        UserReportedFoundScreen.id: (context) => UserReportedFoundScreen(),
        RegistrationScreen.id: (context) => RegistrationScreen(),
        LoginScreen.id: (context) => LoginScreen(),
        PendingApprovalsScreen.id: (context) => PendingApprovalsScreen(),
        ClaimRequestsScreen.id: (context) => ClaimRequestsScreen(),
        FavoritesScreen.id: (context) => FavoritesScreen(),
        NotificationsScreen.id: (context) => NotificationsScreen(),
        ProfileScreen.id: (context) => ProfileScreen(),
      },
      theme: ThemeData.light().copyWith(
        colorScheme: ColorScheme.light(
          primary: Colors.black26,
          onPrimary: Colors.black26,
          onSurface: Colors.black,
        ),
        dialogBackgroundColor: Colors.black26,
      ),
    );
  }
}