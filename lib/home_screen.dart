import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/providers/deal_provider.dart';
import 'package:realestatepro/providers/note_provider.dart';
import 'package:realestatepro/providers/auth_provider.dart';
import 'package:realestatepro/app/routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ObjectProvider>().loadObjects();
      context.read<ClientProvider>().loadClients();
      context.read<DealProvider>().loadDeals();
      context.read<NoteProvider>().loadNotes();
    });
  }

  Widget _card(String title, int count, VoidCallback onTap, IconData icon, Color color) {
    return Card(
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Всего: $count'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final objectCount = context.watch<ObjectProvider>().objects.length;
    final clientCount = context.watch<ClientProvider>().clients.length;
    final dealCount = context.watch<DealProvider>().deals.length;
    final noteCount = context.watch<NoteProvider>().notes.length;
    final currentUser = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        actions: [
          if (currentUser != null && currentUser.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () => Navigator.pushNamed(context, Routes.adminDashboard),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card('Объекты недвижимости', objectCount, () => Navigator.pushNamed(context, Routes.objects),
              Icons.apartment, Colors.blue),
          _card('Клиенты', clientCount, () => Navigator.pushNamed(context, Routes.clients),
              Icons.person, Colors.green),
          _card('Сделки', dealCount, () => Navigator.pushNamed(context, Routes.deals),
              Icons.handshake, Colors.orange),
          _card('Заметки', noteCount, () => Navigator.pushNamed(context, Routes.notes),
              Icons.note, Colors.purple),
        ],
      ),
    );
  }
}