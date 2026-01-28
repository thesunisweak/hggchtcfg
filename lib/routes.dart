import 'package:realestatepro/screens/auth/login_screen.dart';
import 'package:realestatepro/screens/auth/register_screen.dart';
import 'package:realestatepro/screens/home/home_screen.dart';
import 'package:realestatepro/screens/objects/objects_list_screen.dart';
import 'package:realestatepro/screens/clients/clients_list_screen.dart';
import 'package:realestatepro/screens/deals/deals_list_screen.dart';
import 'package:realestatepro/screens/notes/notes_screen.dart';
import 'package:realestatepro/screens/admins/admin_dashboard_screen.dart';
import 'package:flutter/widgets.dart';

class Routes {
  // ---------- Route names ----------
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String objects = '/objects';
  static const String clients = '/clients';
  static const String deals = '/deals';
  static const String notes = '/notes';
  static const String adminDashboard = '/admin_dashboard';

  // ---------- Route map ----------
  static final Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    home: (context) => const HomeScreen(),
    objects: (context) => const ObjectsListScreen(),
    clients: (context) => const ClientsListScreen(),
    deals: (context) => const DealsListScreen(),
    notes: (context) => const NotesScreen(),
    adminDashboard: (context) => const AdminDashboardScreen(),
  };
}
