import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/service.dart';
import '../models/staff.dart';
import '../models/cart_item.dart';
import '../models/customer.dart';
import '../models/salon_settings.dart';
import '../models/bill.dart';
import '../services/storage_service.dart';

class BillingProvider extends ChangeNotifier {
  final StorageService _storageService;

  BillingProvider(this._storageService) {
    _loadData();
  }

  // Data
  List<Service> _services = [];
  List<Staff> _staff = [];
  SalonSettings _settings = SalonSettings(name: 'Premium Gents Salon');
  List<CartItem> _cart = [];
  
  // Customer data
  String _customerName = '';
  String _customerPhone = '';
  Customer? _customerHistory;
  bool _isExistingCustomer = false;
  bool _isLoadingCustomer = false;
  
  // Billing data
  double _discount = 0;
  bool _gstEnabled = true;
  double _cashPaid = 0;
  double _upiPaid = 0;
  String _currentBillNumber = '001';
  
  // Selected category
  String _selectedCategory = 'Haircut';

  // Getters
  List<Service> get services => _services;
  List<Staff> get staff => _staff;
  SalonSettings get settings => _settings;
  List<CartItem> get cart => _cart;
  String get customerName => _customerName;
  String get customerPhone => _customerPhone;
  Customer? get customerHistory => _customerHistory;
  bool get isExistingCustomer => _isExistingCustomer;
  bool get isLoadingCustomer => _isLoadingCustomer;
  double get discount => _discount;
  bool get gstEnabled => _gstEnabled;
  double get cashPaid => _cashPaid;
  double get upiPaid => _upiPaid;
  String get currentBillNumber => _currentBillNumber;
  String get selectedCategory => _selectedCategory;

  // Computed values
  double get subtotal => _cart.fold(0, (sum, item) => sum + item.total);
  double get discountAmount => (subtotal * _discount) / 100;
  double get afterDiscount => subtotal - discountAmount;
  double get gstAmount => _gstEnabled ? (afterDiscount * _settings.gstRate) / 100 : 0;
  double get grandTotal => afterDiscount + gstAmount;
  double get totalPaid => _cashPaid + _upiPaid;
  double get changeToReturn => totalPaid - grandTotal;
  double get pendingAmount => grandTotal - totalPaid;

  List<String> get categories {
    final cats = _services.map((s) => s.category).toSet().toList();
    cats.sort();
    return cats;
  }

  List<Service> get filteredServices {
    return _services.where((s) => s.category == _selectedCategory).toList();
  }

  List<Staff> get activeStaff {
    return _staff.where((s) => s.active).toList();
  }

  // Load initial data
  Future<void> _loadData() async {
    _services = await _storageService.getServices();
    _staff = await _storageService.getStaff();
    _settings = await _storageService.getSettings();
    _gstEnabled = _settings.gstEnabled;
    _currentBillNumber = await _storageService.getNextBillNumber();
    
    if (categories.isNotEmpty) {
      _selectedCategory = categories.first;
    }
    
    notifyListeners();
  }

  // Category selection
  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Cart operations
  void addToCart(Service service) {
    final existingIndex = _cart.indexWhere((item) => item.serviceId == service.id);
    
    if (existingIndex != -1) {
      _cart[existingIndex] = _cart[existingIndex].copyWith(
        quantity: _cart[existingIndex].quantity + 1,
      );
    } else {
      _cart.add(CartItem(
        id: const Uuid().v4(),
        serviceId: service.id,
        serviceName: service.name,
        price: service.price,
        quantity: 1,
      ));
    }
    
    notifyListeners();
  }

  void updateQuantity(String itemId, int delta) {
    final index = _cart.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      final newQuantity = (_cart[index].quantity + delta).clamp(1, 99);
      _cart[index] = _cart[index].copyWith(quantity: newQuantity);
      notifyListeners();
    }
  }

  void removeFromCart(String itemId) {
    _cart.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void updateStaff(String itemId, String staffId, String staffName) {
    final index = _cart.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _cart[index] = _cart[index].copyWith(
        staffId: staffId,
        staffName: staffName,
      );
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // Customer operations
  void setCustomerName(String name) {
    _customerName = name;
    notifyListeners();
  }

  Future<void> setCustomerPhone(String phone) async {
    _customerPhone = phone;
    
    if (phone.length == 10) {
      _isLoadingCustomer = true;
      notifyListeners();
      
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      final customer = await _storageService.findCustomerByPhone(phone);
      
      if (customer != null) {
        _customerHistory = customer;
        _customerName = customer.name;
        _isExistingCustomer = true;
      } else {
        _customerHistory = null;
        _isExistingCustomer = false;
        _customerName = '';
      }
      
      _isLoadingCustomer = false;
    } else {
      _customerHistory = null;
      _isExistingCustomer = false;
    }
    
    notifyListeners();
  }

  Future<String?> saveNewCustomer() async {
    if (_customerName.isEmpty || _customerPhone.length != 10) {
      return 'Please enter valid name and 10-digit phone';
    }
    
    try {
      final newCustomer = Customer(
        id: const Uuid().v4(),
        name: _customerName,
        phone: _customerPhone,
        totalVisits: 0,
        totalHaircuts: 0,
      );
      
      await _storageService.addCustomer(newCustomer);
      
      _customerHistory = newCustomer;
      _isExistingCustomer = true;
      notifyListeners();
      
      return null; // Success
    } catch (e) {
      return e.toString();
    }
  }

  // Billing operations
  void setDiscount(double value) {
    _discount = value.clamp(0, 20);
    notifyListeners();
  }

  void toggleGst() {
    _gstEnabled = !_gstEnabled;
    notifyListeners();
  }

  void setCashPaid(double value) {
    _cashPaid = value;
    notifyListeners();
  }

  void setUpiPaid(double value) {
    _upiPaid = value;
    notifyListeners();
  }

  // Validation
  String? validateBill() {
    if (_cart.isEmpty) {
      return 'Please add services to cart';
    }
    
    final itemsWithoutStaff = _cart.where((item) => item.staffId.isEmpty).toList();
    if (itemsWithoutStaff.isNotEmpty) {
      return 'Please assign staff to all services';
    }
    
    if (_customerPhone.isEmpty || _customerPhone.length != 10) {
      return 'Please enter valid 10-digit phone number';
    }
    
    if (totalPaid < grandTotal) {
      return 'Pending amount: ₹${pendingAmount.toStringAsFixed(2)}';
    }
    
    return null; // Valid
  }

  // Save bill and reset
  Future<Bill> saveBill() async {
    final customer = _customerHistory ?? Customer(
      id: const Uuid().v4(),
      name: _customerName.isEmpty ? 'Walk-in Customer' : _customerName,
      phone: _customerPhone,
      totalVisits: 1,
      totalHaircuts: _cart.where((item) => 
        item.serviceName.toLowerCase().contains('haircut')
      ).length,
    );

    final bill = Bill(
      id: const Uuid().v4(),
      billNumber: _currentBillNumber,
      date: DateTime.now(),
      customer: customer,
      items: List.from(_cart),
      subtotal: subtotal,
      discount: _discount,
      gstEnabled: _gstEnabled,
      gstAmount: gstAmount,
      total: grandTotal,
      cashPaid: _cashPaid,
      upiPaid: _upiPaid,
    );

    await _storageService.saveBill(bill);

    // Update customer visit count
    if (_isExistingCustomer && _customerHistory != null) {
      final updatedCustomer = _customerHistory!.copyWith(
        totalVisits: _customerHistory!.totalVisits + 1,
        totalHaircuts: _customerHistory!.totalHaircuts + _cart.where((item) =>
          item.serviceName.toLowerCase().contains('haircut')
        ).length,
      );
      await _storageService.updateCustomer(updatedCustomer);
    }

    // Reset form
    _cart.clear();
    _customerName = '';
    _customerPhone = '';
    _discount = 0;
    _cashPaid = 0;
    _upiPaid = 0;
    _customerHistory = null;
    _isExistingCustomer = false;
    _currentBillNumber = await _storageService.getNextBillNumber();

    notifyListeners();

    return bill;
  }

  // Refresh services (after admin updates)
  Future<void> refreshServices() async {
    _services = await _storageService.getServices();
    notifyListeners();
  }

  Future<void> refreshStaff() async {
    _staff = await _storageService.getStaff();
    notifyListeners();
  }

  Future<void> refreshSettings() async {
    _settings = await _storageService.getSettings();
    _gstEnabled = _settings.gstEnabled;
    notifyListeners();
  }
}
