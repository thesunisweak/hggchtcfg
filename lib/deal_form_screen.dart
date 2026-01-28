import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/deal_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/models/deal.dart';

class DealFormScreen extends StatefulWidget {
  final Deal? deal;
  const DealFormScreen({super.key, this.deal});

  @override
  State<DealFormScreen> createState() => _DealFormScreenState();
}

class _DealFormScreenState extends State<DealFormScreen> {
  int? _objectId;
  int? _clientId;
  String _status = 'Переговоры';
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ObjectProvider>().loadObjects();
      context.read<ClientProvider>().loadClients();
    });

    if (widget.deal != null) {
      _objectId = widget.deal!.objectId;
      _clientId = widget.deal!.clientId;
      _status = widget.deal!.status;
      _date = widget.deal!.date;
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() async {
    if (_objectId == null || _clientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите объект и клиента')),
      );
      return;
    }

    final provider = context.read<DealProvider>();

    if (widget.deal == null) {
      await provider.addDeal(
        objectId: _objectId!,
        clientId: _clientId!,
        status: _status,
        date: _date,
      );
    } else {
      final deal = Deal(
        id: widget.deal!.id,
        objectId: _objectId!,
        clientId: _clientId!,
        status: _status,
        date: _date,
        commission: widget.deal!.commission,
      );
      await provider.updateDeal(deal);
    }

    Navigator.pop(context);
  }

  double _getCommission() {
    if (_objectId == null) return 0.0;
    final obj = context
        .watch<ObjectProvider>()
        .objects
        .firstWhere((o) => o.id == _objectId, orElse: () => throw Exception());
    return obj.price * 0.03; // 3%
  }

  @override
  Widget build(BuildContext context) {
    final objects = context.watch<ObjectProvider>().objects;
    final clients = context.watch<ClientProvider>().clients;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deal == null ? 'Добавить сделку' : 'Редактировать сделку'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: _objectId,
              decoration: const InputDecoration(labelText: 'Объект'),
              items: objects
                  .map((o) => DropdownMenuItem(value: o.id, child: Text(o.address)))
                  .toList(),
              onChanged: (value) => setState(() => _objectId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _clientId,
              decoration: const InputDecoration(labelText: 'Клиент'),
              items: clients
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (value) => setState(() => _clientId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Статус сделки'),
              items: const [
                DropdownMenuItem(value: 'Переговоры', child: Text('Переговоры')),
                DropdownMenuItem(value: 'Завершена', child: Text('Завершена')),
                DropdownMenuItem(value: 'Отменена', child: Text('Отменена')),
              ],
              onChanged: (value) => setState(() => _status = value!),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text('Дата сделки: ${DateFormat('yyyy-MM-dd').format(_date)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDate,
            ),
            const SizedBox(height: 12),
            if (_objectId != null)
              Text('Комиссия: ${_getCommission().toStringAsFixed(2)} ₽', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _save, child: const Text('Сохранить')),
          ],
        ),
      ),
    );
  }
}