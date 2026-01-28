import 'package:realestatepro/database/tables.dart';
import 'dart:convert';

class Deal {
  final int? id;
  final int objectId;
  final int clientId;
  final String status; // Переговоры / Завершена / Отменена
  final DateTime date;
  final double commission; // процент комиссии (например, 5.0)
  final DateTime? reminder; // Напоминание

  Deal({
    this.id,
    required this.objectId,
    required this.clientId,
    required this.status,
    required this.date,
    this.commission = 5.0,
    this.reminder,
  });

  double calculateCommission(double price) => price * commission / 100;

  Map<String, dynamic> toMap() {
    return {
      DealFields.id: id,
      DealFields.objectId: objectId,
      DealFields.clientId: clientId,
      DealFields.status: status,
      DealFields.date: date.toIso8601String(),
      DealFields.commission: commission,
      DealFields.reminder: reminder?.toIso8601String(),
    };
  }

  factory Deal.fromMap(Map<String, dynamic> map) {
    return Deal(
      id: map[DealFields.id] as int?,
      objectId: map[DealFields.objectId] as int,
      clientId: map[DealFields.clientId] as int,
      status: map[DealFields.status] as String,
      date: DateTime.parse(map[DealFields.date] as String),
      commission: (map[DealFields.commission] as num?)?.toDouble() ?? 5.0,
      reminder: map[DealFields.reminder] != null
          ? DateTime.parse(map[DealFields.reminder] as String)
          : null,
    );
  }
}