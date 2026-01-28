import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/admin_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/providers/deal_provider.dart';
import 'package:realestatepro/providers/note_provider.dart';
import 'package:realestatepro/models/user.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadUsers();
      context.read<ObjectProvider>().loadObjects();
      context.read<ClientProvider>().loadClients();
      context.read<DealProvider>().loadDeals();
      context.read<NoteProvider>().loadNotes();
    });
  }

  void _showEditUserDialog(User user) {
    final usernameController = TextEditingController(text: user.username);
    final passwordController = TextEditingController();
    String role = user.role;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Редактировать пользователя'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Имя пользователя'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Пароль'),
              obscureText: true,
            ),
            DropdownButtonFormField<String>(
              value: role,
              items: const [
                DropdownMenuItem(value: 'realtor', child: Text('Риелтор')),
                DropdownMenuItem(value: 'admin', child: Text('Администратор')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => role = v);
              },
              decoration: const InputDecoration(labelText: 'Роль'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (usernameController.text.isNotEmpty) {
                final updatedUser = User(
                  id: user.id,
                  username: usernameController.text,
                  password: passwordController.text.isNotEmpty
                      ? passwordController.text
                      : user.password,
                  role: role,
                );
                context.read<AdminProvider>().updateUser(updatedUser);
                Navigator.pop(context);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, int count, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
        title: Text(title),
        trailing: Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final objectCount = context.watch<ObjectProvider>().objects.length;
    final clientCount = context.watch<ClientProvider>().clients.length;
    final dealCount = context.watch<DealProvider>().deals.length;
    final noteCount = context.watch<NoteProvider>().notes.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Админ-панель')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Статистика', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _statCard('Объекты недвижимости', objectCount, Icons.apartment, Colors.blue),
            _statCard('Клиенты', clientCount, Icons.person, Colors.green),
            _statCard('Сделки', dealCount, Icons.handshake, Colors.orange),
            _statCard('Заметки', noteCount, Icons.note, Colors.purple),
            const SizedBox(height: 20),
            const Text('Управление пользователями', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: admin.users.length,
              itemBuilder: (_, index) {
                final user = admin.users[index];
                return Card(
                  child: ListTile(
                    title: Text(user.username),
                    subtitle: Text(user.role),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showEditUserDialog(user),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            if (user.role != 'admin') {
                              context.read<AdminProvider>().deleteUser(user.id!);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Нельзя удалить администратора')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}