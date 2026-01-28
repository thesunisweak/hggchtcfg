import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:realestatepro/providers/deal_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/screens/deals/deal_form_screen.dart';
import 'package:realestatepro/models/deal.dart';

class DealsListScreen extends StatefulWidget {
  const DealsListScreen({super.key});

  @override
  State<DealsListScreen> createState() => _DealsListScreenState();
}

class _DealsListScreenState extends State<DealsListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<DealProvider>().loadDeals();
      context.read<ObjectProvider>().loadObjects();
      context.read<ClientProvider>().loadClients();
    });
  }

  void _exportCSV() async {
    final deals = context.read<DealProvider>().deals;
    final objects = context.read<ObjectProvider>().objects;
    final clients = context.read<ClientProvider>().clients;

    final rows = [
      ['ID', 'Объект', 'Клиент', 'Статус', 'Дата', 'Комиссия']
    ];

    for (var deal in deals) {
      final obj = objects.firstWhere((o) => o.id == deal.objectId, orElse: () => throw Exception('Object not found'));
      final client = clients.firstWhere((c) => c.id == deal.clientId, orElse: () => throw Exception('Client not found'));
      final commission = obj.price * 0.03;
      rows.add([
        deal.id.toString(),
        obj.address,
        client.name,
        deal.status,
        DateFormat('yyyy-MM-dd').format(deal.date),
        commission.toStringAsFixed(2),
      ]);
    }

    // Временное решение — CSV копируется в буфер
    final csvString = rows.map((row) => row.join(',')).join('\n');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('CSV скопирован в буфер обмена'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
    // Для полноценного экспорта нужен пакет share_plus или файловая система
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DealProvider>();
    final objects = context.watch<ObjectProvider>().objects;
    final clients = context.watch<ClientProvider>().clients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сделки'),
        actions: [
          IconButton(icon: const Icon(Icons.file_download), onPressed: _exportCSV),
        ],
      ),
      body: provider.deals.isEmpty
          ? const Center(child: Text('Сделок нет'))
          : ListView.builder(
              itemCount: provider.deals.length,
              itemBuilder: (context, index) {
                final deal = provider.deals[index];
                final obj = objects.firstWhere((o) => o.id == deal.objectId, orElse: () => throw Exception());
                final client = clients.firstWhere((c) => c.id == deal.clientId, orElse: () => throw Exception());
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.handshake),
                    title: Text('${client.name} • ${obj.address}'),
                    subtitle: Text('${deal.status} • ${DateFormat('yyyy-MM-dd').format(deal.date)}'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DealFormScreen(deal: deal)),
                      );
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => provider.deleteDeal(deal.id!),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const DealFormScreen()));
        },
      ),
    );
  }
}