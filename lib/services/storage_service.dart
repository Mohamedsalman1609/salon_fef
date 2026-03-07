import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/service.dart';
import '../models/staff.dart';
import '../models/customer.dart';
import '../models/salon_settings.dart';
import '../models/bill.dart';
import '../models/expense.dart';

class StorageService {
  static const String _servicesKey = 'services';
  static const String _staffKey = 'staff';
  static const String _customersKey = 'salon_customers';
  static const String _settingsKey = 'salon_settings';
  static const String _billsKey = 'bills';
  static const String _billCounterKey = 'bill_counter';
  static const String _expensesKey = 'expenses';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Initialize with mock data if first time
    if (!_prefs!.containsKey(_servicesKey)) {
      await _initializeDefaultData();
    }
  }

  // Initialize default mock data
  Future<void> _initializeDefaultData() async {
    // Default services
    final defaultServices = [
      // Haircut
      Service(id: 's1', name: 'Regular Haircut', category: 'Haircut', price: 150),
      Service(id: 's2', name: 'Premium Haircut', category: 'Haircut', price: 250),
      Service(id: 's3', name: 'Kids Haircut', category: 'Haircut', price: 100),
      Service(id: 's4', name: 'Hair Styling', category: 'Haircut', price: 200),
      
      // Beard/Shave
      Service(id: 's5', name: 'Beard Trim', category: 'Beard/Shave', price: 80),
      Service(id: 's6', name: 'Clean Shave', category: 'Beard/Shave', price: 100),
      Service(id: 's7', name: 'Beard Styling', category: 'Beard/Shave', price: 150),
      Service(id: 's8', name: 'Hot Towel Shave', category: 'Beard/Shave', price: 200),
      
      // Hair Color
      Service(id: 's9', name: 'Basic Hair Color', category: 'Hair Color', price: 300, isStartsFrom: true),
      Service(id: 's10', name: 'Premium Hair Color', category: 'Hair Color', price: 500, isStartsFrom: true),
      Service(id: 's11', name: 'Beard Color', category: 'Hair Color', price: 200),
      Service(id: 's12', name: 'Highlights', category: 'Hair Color', price: 800, isStartsFrom: true),
      
      // Facial
      Service(id: 's13', name: 'Basic Facial', category: 'Facial', price: 250),
      Service(id: 's14', name: 'Deep Cleansing Facial', category: 'Facial', price: 400),
      Service(id: 's15', name: 'Anti-Aging Facial', category: 'Facial', price: 600),
      Service(id: 's16', name: 'Face Massage', category: 'Facial', price: 150),
      
      // Spa/Treatment
      Service(id: 's17', name: 'Head Massage', category: 'Spa/Treatment', price: 150),
      Service(id: 's18', name: 'Hair Spa', category: 'Spa/Treatment', price: 400),
      Service(id: 's19', name: 'Dandruff Treatment', category: 'Spa/Treatment', price: 350),
      Service(id: 's20', name: 'Hair Fall Treatment', category: 'Spa/Treatment', price: 500),
      
      // Combo Offers
      Service(id: 's21', name: 'Haircut + Beard', category: 'Combo Offers', price: 200),
      Service(id: 's22', name: 'Haircut + Facial', category: 'Combo Offers', price: 350),
      Service(id: 's23', name: 'Complete Grooming', category: 'Combo Offers', price: 500),
      Service(id: 's24', name: 'Deluxe Package', category: 'Combo Offers', price: 800),
    ];
    
    // Default staff
    final defaultStaff = [
      Staff(id: 'staff1', name: 'Ravi', active: true),
      Staff(id: 'staff2', name: 'Dhanush', active: true),
      Staff(id: 'staff3', name: 'Kumar', active: true),
      Staff(id: 'staff4', name: 'Prakash', active: true),
    ];
    
    // Default settings
    final defaultSettings = SalonSettings(
      name: 'Premium Gents Salon',
      logo: '✂️',
      gstEnabled: true,
      gstRate: 18.0,
      billFooter: 'Thank you for visiting! Come again.',
      language: 'english',
    );
    
    await saveServices(defaultServices);
    await saveStaff(defaultStaff);
    await saveSettings(defaultSettings);
  }

  // Services CRUD
  Future<List<Service>> getServices() async {
    final jsonString = _prefs!.getString(_servicesKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Service.fromJson(json)).toList();
  }

  Future<void> saveServices(List<Service> services) async {
    final jsonString = json.encode(services.map((s) => s.toJson()).toList());
    await _prefs!.setString(_servicesKey, jsonString);
  }

  Future<void> addService(Service service) async {
    final services = await getServices();
    services.add(service);
    await saveServices(services);
  }

  Future<void> updateService(Service service) async {
    final services = await getServices();
    final index = services.indexWhere((s) => s.id == service.id);
    if (index != -1) {
      services[index] = service;
      await saveServices(services);
    }
  }

  Future<void> deleteService(String id) async {
    final services = await getServices();
    services.removeWhere((s) => s.id == id);
    await saveServices(services);
  }

  // Staff CRUD
  Future<List<Staff>> getStaff() async {
    final jsonString = _prefs!.getString(_staffKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Staff.fromJson(json)).toList();
  }

  Future<void> saveStaff(List<Staff> staff) async {
    final jsonString = json.encode(staff.map((s) => s.toJson()).toList());
    await _prefs!.setString(_staffKey, jsonString);
  }

  Future<void> addStaff(Staff staff) async {
    final staffList = await getStaff();
    staffList.add(staff);
    await saveStaff(staffList);
  }

  Future<void> updateStaff(Staff staff) async {
    final staffList = await getStaff();
    final index = staffList.indexWhere((s) => s.id == staff.id);
    if (index != -1) {
      staffList[index] = staff;
      await saveStaff(staffList);
    }
  }

  Future<void> deleteStaff(String id) async {
    final staffList = await getStaff();
    staffList.removeWhere((s) => s.id == id);
    await saveStaff(staffList);
  }

  // Customer CRUD
  Future<List<Customer>> getCustomers() async {
    final jsonString = _prefs!.getString(_customersKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Customer.fromJson(json)).toList();
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    final jsonString = json.encode(customers.map((c) => c.toJson()).toList());
    await _prefs!.setString(_customersKey, jsonString);
  }

  Future<Customer?> findCustomerByPhone(String phone) async {
    final customers = await getCustomers();
    try {
      return customers.firstWhere((c) => c.phone == phone);
    } catch (e) {
      return null;
    }
  }

  Future<void> addCustomer(Customer customer) async {
    final customers = await getCustomers();
    
    // Check for duplicate phone
    final exists = customers.any((c) => c.phone == customer.phone);
    if (exists) {
      throw Exception('Customer with this phone already exists');
    }
    
    customers.add(customer);
    await saveCustomers(customers);
  }

  Future<void> updateCustomer(Customer customer) async {
    final customers = await getCustomers();
    final index = customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      customers[index] = customer;
      await saveCustomers(customers);
    }
  }

  // Settings
  Future<SalonSettings> getSettings() async {
    final jsonString = _prefs!.getString(_settingsKey);
    if (jsonString == null) {
      return SalonSettings(name: 'Premium Gents Salon');
    }
    
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return SalonSettings.fromJson(json);
  }

  Future<void> saveSettings(SalonSettings settings) async {
    final jsonString = json.encode(settings.toJson());
    await _prefs!.setString(_settingsKey, jsonString);
  }

  // Bills
  Future<List<Bill>> getBills() async {
    final jsonString = _prefs!.getString(_billsKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Bill.fromJson(json)).toList();
  }

  Future<void> saveBill(Bill bill) async {
    final bills = await getBills();
    bills.add(bill);
    
    final jsonString = json.encode(bills.map((b) => b.toJson()).toList());
    await _prefs!.setString(_billsKey, jsonString);
  }

  // Expenses
  Future<List<Expense>> getExpenses() async {
    final jsonString = _prefs!.getString(_expensesKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Expense.fromJson(json)).toList();
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final jsonString = json.encode(expenses.map((e) => e.toJson()).toList());
    await _prefs!.setString(_expensesKey, jsonString);
  }

  Future<void> addExpense(Expense expense) async {
    final expenses = await getExpenses();
    expenses.add(expense);
    await saveExpenses(expenses);
  }

  // Bill number generation
  Future<String> getNextBillNumber() async {
    final counter = _prefs!.getInt(_billCounterKey) ?? 0;
    final newCounter = counter + 1;
    await _prefs!.setInt(_billCounterKey, newCounter);
    
    return newCounter.toString().padLeft(3, '0');
  }

  // Clear all data (for testing)
  Future<void> clearAllData() async {
    await _prefs!.clear();
    await _initializeDefaultData();
  }
}
