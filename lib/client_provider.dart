import 'package:flutter/material.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/database/tables.dart';
import 'package:realestatepro/models/client.dart';

class ClientProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  List<Client> _clients = [];

  List<Client> get clients => _clients;

  // Загрузка всех клиентов
  Future<void> loadClients() async {
    final data = await _db.getClients();
    _clients = data.map((e) => Client.fromMap(e)).toList();
    notifyListeners();
  }

  // Добавление клиента
  Future<void> addClient(String name, String phone, String type, {String email = ''}) async {
    final data = {
      ClientFields.name: name,
      ClientFields.phone: phone,
      ClientFields.email: email,
      ClientFields.type: type,
      ClientFields.isVip: 0, // по умолчанию
    };
    await _db.insertClient(data);
    await loadClients();
  }

  // Обновление клиента
  Future<void> updateClient(Client client) async {
    final data = {
      ClientFields.name: client.name,
      ClientFields.phone: client.phone,
      ClientFields.email: client.email,
      ClientFields.type: client.type,
      ClientFields.isVip: client.isVip ? 1 : 0,
    };
    await _db.updateClient(data, client.id!);
    await loadClients();
  }

  // Удаление клиента
  Future<void> deleteClient(int id) async {
    await _db.deleteClient(id);
    await loadClients();
  }
}