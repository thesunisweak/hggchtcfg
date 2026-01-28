import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/app/routes.dart';
import 'package:realestatepro/providers/auth_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/providers/deal_provider.dart';
import 'package:realestatepro/providers/note_provider.dart';
import 'package:realestatepro/database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database; // инициализация базы
  runApp(const RealtorApp());
}

class RealtorApp extends StatelessWidget {
  const RealtorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ObjectProvider()),
        ChangeNotifierProvider(create: (_) => ClientProvider()),
        ChangeNotifierProvider(create: (_) => DealProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'RealEstatePro',
            theme: ThemeData(primarySwatch: Colors.blue),
            initialRoute: auth.isLoggedIn ? Routes.home : Routes.login,
            routes: Routes.routes,
          );
        },
      ),
    );
  }
}