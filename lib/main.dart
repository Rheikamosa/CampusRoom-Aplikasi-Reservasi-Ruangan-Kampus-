import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
// 1. Screens Auth
import 'screens/auth/splash.dart';
import 'screens/auth/role.dart';

// 2. Screens User
import 'screens/user/user_login.dart';
import 'screens/user/user_register.dart';
import 'screens/user/user_home.dart';
import 'screens/user/user_room_schedule.dart';
import 'screens/user/user_booking.dart';
import 'screens/user/user_booking_success.dart';
import 'screens/user/user_history.dart';
import 'screens/user/user_support.dart';
import 'screens/user/user_profile.dart';
import 'screens/user/user_notif.dart';

// 3. Screens Admin
import 'screens/admin/admin_login.dart';
import 'screens/admin/admin_home.dart';
import 'screens/admin/admin_room.dart';
import 'screens/admin/admin_time.dart';
import 'screens/admin/admin_room_edit.dart';
import 'screens/admin/admin_time_edit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Room',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF34699A)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),

      initialRoute: '/splash',
      routes: {
        // Rute Auth
        '/splash': (context) => const SplashScreen(),
        '/role': (context) => const RoleSelectionScreen(),

        // Rute User
        '/user-login': (context) => const UserLoginScreen(),
        '/user-register': (context) => const UserRegisterScreen(),
        '/home': (context) => const UserHomeScreen(),
        '/schedule': (context) => const UserRoomScheduleScreen(),
        '/booking': (context) => const UserBookingScreen(),
        '/booking-success': (context) => const UserBookingSuccessScreen(),
        '/history': (context) => const UserHistoryScreen(),
        '/support': (context) => const UserSupportScreen(),
        '/profile': (context) => const UserProfileScreen(),
        '/notif': (context) => const UserNotifScreen(),

        // Rute Admin
        '/admin-login': (context) => const AdminLoginScreen(),
        '/admin-home': (context) => const AdminHomeScreen(),
        '/admin-room': (context) => const AdminRoomScreen(),
        '/admin-time': (context) => const AdminTimeScreen(),
        '/admin-room-edit': (context) => const AdminEditRoomScreen(),
        '/admin-time-edit': (context) => const AdminEditTimeScreen(),
      },
    );
  }
}
