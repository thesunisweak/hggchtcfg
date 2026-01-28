import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/screens/clients/client_form_screen.dart';

class ClientsListScreen extends StatefulWidget {
  const ClientsListScreen({super.key});

  @override
  State<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends State<ClientsListScreen> {
  String _filter = 'Все';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ClientProvider>().loadClients();
      context.read<ObjectProvider>().loadObjects();
    });
  }

  List<dynamic> _applyFilter(List<dynamic> clients) {
    switch (_filter) {
      case 'Активные':
        return clients.where((c) => c.type == 'Покупатель').toList();
      case 'Потенциальные':
        return clients.where((c) => c.type == 'Продавец').toList();
      case 'VIP':
        return clients.where((c) => c.isVip).toList();
      default:
        return clients;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClientProvider>();
    final filteredClients = _applyFilter(provider.clients);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Клиенты'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _filter = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Все', child: Text('Все')),
              PopupMenuItem(value: 'Активные', child: Text('Активные')),
              PopupMenuItem(value: 'Потенциальные', child: Text('Потенциальные')),
              PopupMenuItem(value: 'VIP', child: Text('VIP')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: filteredClients.isEmpty
          ? const Center(child: Text('Клиенты отсутствуют'))
          : ListView.builder(
              itemCount: filteredClients.length,
              itemBuilder: (context, index) {
                final client = filteredClients[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(client.name),
                    subtitle: Text(
                      '${client.type} • ${client.phone}${client.isVip ? ' • VIP' : ''}',
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClientFormScreen(client: client),
                        ),
                      );
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => context.read<ClientProvider>().deleteClient(client.id!),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ClientFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}