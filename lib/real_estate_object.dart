import 'dart:convert';
import 'package:realestatepro/database/tables.dart';

class RealEstateObject {
  final int? id;
  final String address;
  final int price;
  final String type;   // Квартира / Дом / Коммерция
  final String status; // Свободен / Продан / В резерве
  final List<String> photos; // Ссылки на фото
  final String district; // Район

  RealEstateObject({
    this.id,
    required this.address,
    required this.price,
    required this.type,
    required this.status,
    this.photos = const [],
    this.district = '',
  });

  Map<String, dynamic> toMap() {
    return {
      ObjectFields.id: id,
      ObjectFields.address: address,
      ObjectFields.price: price,
      ObjectFields.type: type,
      ObjectFields.status: status,
      ObjectFields.photos: jsonEncode(photos),
      ObjectFields.district: district,
    };
  }

  factory RealEstateObject.fromMap(Map<String, dynamic> map) {
    return RealEstateObject( // ← ИСПРАВЛЕНО: было RealEstateityObject
      id: map[ObjectFields.id] as int?,
      address: map[ObjectFields.address] as String,
      price: map[ObjectFields.price] as int,
      type: map[ObjectFields.type] as String,
      status: map[ObjectFields.status] as String,
      photos: map[ObjectFields.photos] != null
          ? List<String>.from(jsonDecode(map[ObjectFields.photos] as String))
          : [],
      district: map[ObjectFields.district] as String? ?? '',
    );
  }
}