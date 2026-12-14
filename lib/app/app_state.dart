import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/models.dart';
import '../data/dashboard_repository.dart';
import '../features/identity/data/encrypted_document_vault.dart';

class AppState extends ChangeNotifier {
  static const FlutterSecureStorage _preferences = FlutterSecureStorage();
  final DashboardRepository repository = AssetDashboardRepository();
  DashboardData? data;
  bool loading = true,
      failDashboard = false,
      failLiveness = false,
      failCardEligibility = false,
      hideBalance = false,
      darkOverride = false,
      useSystemTheme = true;
  String? error;
  Future<void> init() async {
    await const EncryptedDocumentVault().purgeStale();
    hideBalance = (await _preferences.read(key: 'hide_balance')) == 'true';
    useSystemTheme = (await _preferences.read(key: 'system_theme')) != 'false';
    darkOverride = (await _preferences.read(key: 'dark')) == 'true';
    await refresh();
    notifyListeners();
  }

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await repository.load(forceFailure: failDashboard);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> setHide(bool v) async {
    hideBalance = v;
    await _preferences.write(key: 'hide_balance', value: '$v');
    notifyListeners();
  }

  Future<void> setTheme(bool system, bool dark) async {
    useSystemTheme = system;
    darkOverride = dark;
    await _preferences.write(key: 'system_theme', value: '$system');
    await _preferences.write(key: 'dark', value: '$dark');
    notifyListeners();
  }

  void setLivenessFailure(bool value) {
    failLiveness = value;
    notifyListeners();
  }

  void setCardEligibilityFailure(bool value) {
    failCardEligibility = value;
    notifyListeners();
  }

  void walletAdded() {
    if (data != null) data = data!.copyWith(walletStatus: 'In wallet');
    notifyListeners();
  }

  void identitySubmitted() {
    if (data != null) data = data!.copyWith(identityStatus: 'In review');
    notifyListeners();
  }
}
