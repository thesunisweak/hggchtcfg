import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/client_provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/models/client.dart';

class ClientFormScreen extends StatefulWidget {
  final Client? client;
  const ClientFormScreen({super.key, this.client});

  @override
  State<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends State<ClientFormScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String _type = 'Покупатель';
  bool _vip = false;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      _nameController.text = widget.client!.name;
      _phoneController.text = widget.client!.phone;
      _emailController.text = widget.client!.email;
      _type = widget.client!.type;
      _vip = widget.client!.isVip;
    }
  }

  void _save() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Имя и телефон обязательны')),
      );
      return;
    }

    final provider = context.read<ClientProvider>();

    final client = Client(
      id: widget.client?.id,
      name: name,
      phone: phone,
      email: email,
      type: _type,
      isVip: _vip,
    );

    if (widget.client == null) {
      await provider.addClient(name, phone, _type, email: email);
    } else {
      await provider.updateClient(client);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final objects = context.watch<ObjectProvider>().objects;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client == null ? 'Добавить клиента' : 'Редактировать клиента'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'ФИО'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Телефон'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Тип клиента'),
              items: const [
                DropdownMenuItem(value: 'Покупатель', child: Text('Покупатель')),
                DropdownMenuItem(value: 'Продавец', child: Text('Продавец')),
              ],
              onChanged: (value) => setState(() => _type = value!),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: const Text('VIP'),
              value: _vip,
              onChanged: (value) => setState(() => _vip = value!),
            ),
            const SizedBox(height: 12),
            const Text('Привязать объекты'),
            Wrap(
              spacing: 8,
              children: objects.map((obj) {
                return FilterChip(
                  label: Text(obj.address),
                  selected: false,
                  onSelected: (_) {
                    // Привязка временно недоступна — нет поддержки в модели
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Привязка объектов пока не поддерживается')),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _save, child: const Text('Сохранить')),
          ],
        ),
      ),
    );
  }
}