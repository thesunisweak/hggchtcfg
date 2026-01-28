import 'package:flutter/material.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/database/tables.dart';
import 'package:realestatepro/models/real_estate_object.dart';
import 'dart:convert';

class ObjectProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  List<RealEstateObject> _objects = [];

  List<RealEstateObject> get objects => _objects;

  // Загрузка всех объектов
  Future<void> loadObjects() async {
    final data = await _db.getObjects();
    _objects = data.map((e) => RealEstateObject.fromMap(e)).toList();
    notifyListeners();
  }

  // Добавление объекта
  Future<void> addObject({
    required String address,
    required int price,
    required String type,
    required String status,
    required String district,
    List<String>? photos,
  }) async {
    final data = {
      ObjectFields.address: address,
      ObjectFields.price: price,
      ObjectFields.type: type,
      ObjectFields.status: status,
      ObjectFields.photos: photos != null ? jsonEncode(photos) : '[]',
      ObjectFields.district: district,
    };
    await _db.insertObject(data);
    await loadObjects();
  }

  // Обновление объекта
  Future<void> updateObject(RealEstateObject object) async {
    final data = {
      ObjectFields.address: object.address,
      ObjectFields.price: object.price,
      ObjectFields.type: object.type,
      ObjectFields.status: object.status,
      ObjectFields.photos: jsonEncode(object.photos),
      ObjectFields.district: object.district,
    };
    await _db.updateObject(data, object.id!);
    await loadObjects();
  }

  // Удаление объекта
  Future<void> deleteObject(int id) async {
    await _db.deleteObject(id);
    await loadObjects();
  }
}