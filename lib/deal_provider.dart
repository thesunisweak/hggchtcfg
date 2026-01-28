import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/models/deal.dart';

class DealProvider extends ChangeNotifier {
  final List<Deal> _deals = [];

  List<Deal> get deals => _deals;

  // ---------- LOAD ----------
  Future<void> loadDeals() async {
    final data = await DatabaseHelper.instance.getDeals();
    _deals
      ..clear()
      ..addAll(data.map((e) => Deal.fromMap(e)));
    notifyListeners();
  }

  // ---------- ADD ----------
  Future<void> addDeal({
    required int objectId,
    required int clientId,
    required String status,
    required DateTime date,
    double commission = 5.0,
  }) async {
    final deal = Deal(
      objectId: objectId,
      clientId: clientId,
      status: status,
      date: date,
      commission: commission,
    );

    await DatabaseHelper.instance.insertDeal(deal.toMap());
    await loadDeals();
  }

  // ---------- UPDATE ----------
  Future<void> updateDeal(Deal deal) async {
    await DatabaseHelper.instance.updateDeal(deal.toMap(), deal.id!);
    await loadDeals();
  }

  // ---------- DELETE ----------
  Future<void> deleteDeal(int id) async {
    await DatabaseHelper.instance.deleteDeal(id);
    await loadDeals();
  }

  // ---------- EXPORT CSV ----------
  Future<String> exportDealsToCSV() async {
    final header = 'ID,ObjectID,ClientID,Status,Date,Commission\n';
    final rows = _deals.map((d) =>
        '${d.id},${d.objectId},${d.clientId},${d.status},${DateFormat('yyyy-MM-dd').format(d.date)},${d.commission}').join('\n');

    final csv = '$header$rows';

    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/deals_export.csv';
    final file = File(path);
    await file.writeAsString(csv);
    return path;
  }

  // ---------- UPCOMING NOTIFICATIONS ----------
  List<Deal> upcomingDeals(int days) {
    final now = DateTime.now();
    return _deals.where((d) => d.date.isAfter(now) && d.date.isBefore(now.add(Duration(days: days)))).toList();
  }
}