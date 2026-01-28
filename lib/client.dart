import 'dart:convert';
import 'package:realestatepro/database/tables.dart';

class Client {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String type; // Активный / Потенциальный / VIP
  final bool isVip;

  // Примечание: поля notes и objectIds временно удалены из модели,
  // так как они отсутствуют в таблице БД. При необходимости — можно добавить как TEXT-поля.

  Client({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.type = 'Активный',
    this.isVip = false,
  });

  Map<String, dynamic> toMap() {
    return {
      ClientFields.id: id,
      ClientFields.name: name,
      ClientFields.phone: phone,
      ClientFields.email: email,
      ClientFields.type: type,
      ClientFields.isVip: isVip ? 1 : 0,
    };
  }

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map[ClientFields.id] as int?,
      name: map[ClientFields.name] as String,
      phone: map[ClientFields.phone] as String,
      email: map[ClientFields.email] as String? ?? '',
      type: map[ClientFields.type] as String? ?? 'Активный',
      isVip: (map[ClientFields.isVip] as int?) == 1,
    );
  }
}