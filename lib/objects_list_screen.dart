import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/object_provider.dart';
import 'package:realestatepro/screens/objects/object_form_screen.dart';
import 'package:realestatepro/utils/constants.dart';

class ObjectsListScreen extends StatefulWidget {
  const ObjectsListScreen({super.key});

  @override
  State<ObjectsListScreen> createState() => _ObjectsListScreenState();
}

class _ObjectsListScreenState extends State<ObjectsListScreen> {
  String _search = '';
  String _filterType = 'Все';
  String _filterStatus = 'Все';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ObjectProvider>().loadObjects());
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить объект?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              context.read<ObjectProvider>().deleteObject(id);
              Navigator.pop(context);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ObjectProvider>();

    var filteredObjects = provider.objects.where((o) {
      final matchesSearch = o.address.toLowerCase().contains(_search.toLowerCase());
      final matchesType = _filterType == 'Все' || o.type == _filterType;
      final matchesStatus = _filterStatus == 'Все' || o.status == _filterStatus;
      return matchesSearch && matchesType && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Объекты недвижимости')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Поиск по адресу',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => _search = val),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _filterType,
                  decoration: const InputDecoration(labelText: 'Тип'),
                  items: ['Все', ...ObjectTypes.all]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _filterType = val!),
                ),
              ),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _filterStatus,
                  decoration: const InputDecoration(labelText: 'Статус'),
                  items: ['Все', ...ObjectStatus.all]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _filterStatus = val!),
                ),
              ),
            ],
          ),
          Expanded(
            child: filteredObjects.isEmpty
                ? const Center(child: Text('Объектов нет'))
                : ListView.builder(
                    itemCount: filteredObjects.length,
                    itemBuilder: (context, index) {
                      final object = filteredObjects[index];

                      IconData icon;
                      switch (object.type) {
                        case 'Дом':
                          icon = Icons.house;
                          break;
                        case 'Коммерция':
                          icon = Icons.store;
                          break;
                        default:
                          icon = Icons.apartment;
                      }

                      Color statusColor = object.status == 'Продан'
                          ? Colors.grey
                          : object.status == 'В резерве'
                              ? Colors.orange
                              : Colors.green;

                      return Card(
                        child: ListTile(
                          leading: Icon(icon, color: Colors.blue),
                          title: Text(object.address),
                          subtitle: Text('Цена: ${object.price} ₽'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Chip(label: Text(object.status), backgroundColor: statusColor),
                              IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _confirmDelete(object.id!)),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ObjectFormScreen(object: object)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ObjectFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}