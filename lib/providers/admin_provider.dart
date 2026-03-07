import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/service.dart';
import '../models/staff.dart';
import '../models/salon_settings.dart';
import '../models/bill.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';

class AdminProvider extends ChangeNotifier {
  final StorageService _storageService;
  final AuthService _authService;

  AdminProvider(this._storageService, this._authService);

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  // Login
  Future<bool> login(String username, String password) async {
    _isAuthenticated = await _authService.login(username, password);
    notifyListeners();
    return _isAuthenticated;
  }

  // Logout
  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    return await _authService.changePassword(currentPassword, newPassword);
  }

  // Services CRUD
  Future<void> addService(Service service) async {
    await _storageService.addService(service);
    notifyListeners();
  }

  Future<void> updateService(Service service) async {
    await _storageService.updateService(service);
    notifyListeners();
  }

  Future<void> deleteService(String id) async {
    await _storageService.deleteService(id);
    notifyListeners();
  }

  Future<List<Service>> getServices() async {
    return await _storageService.getServices();
  }

  // Staff CRUD
  Future<void> addStaff(Staff staff) async {
    await _storageService.addStaff(staff);
    notifyListeners();
  }

  Future<void> updateStaff(Staff staff) async {
    await _storageService.updateStaff(staff);
    notifyListeners();
  }

  Future<void> deleteStaff(String id) async {
    await _storageService.deleteStaff(id);
    notifyListeners();
  }

  Future<List<Staff>> getStaff() async {
    return await _storageService.getStaff();
  }

  // Settings
  Future<void> updateSettings(SalonSettings settings) async {
    await _storageService.saveSettings(settings);
    notifyListeners();
  }

  Future<SalonSettings> getSettings() async {
    return await _storageService.getSettings();
  }

  // Reports Data
  Future<List<Bill>> getBills() async {
    return await _storageService.getBills();
  }

  Future<List<Expense>> getExpenses() async {
    return await _storageService.getExpenses();
  }

  Future<void> addExpense(Expense expense) async {
    await _storageService.addExpense(expense);
    notifyListeners();
  }
}
