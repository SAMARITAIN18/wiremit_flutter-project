import 'dart:convert';
import 'package:flutter/services.dart';
import '../core/models.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> load({bool forceFailure = false});
}

class AssetDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> load({bool forceFailure = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (forceFailure)
      throw Exception(
          'We could not load your account right now. Check your connection and try again.');
    final raw = await rootBundle.loadString('assets/data/dashboard.json');
    return DashboardData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
