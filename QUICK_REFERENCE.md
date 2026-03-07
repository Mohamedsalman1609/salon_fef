# Flutter Salon POS - Quick Reference Guide

## 🚀 Quick Commands

```bash
# Setup
flutter pub get                          # Install dependencies
flutter pub run build_runner build       # Generate code (if needed)

# Run
flutter run                             # Debug mode
flutter run --release                   # Release mode (faster)
flutter run -d chrome                   # Web (if enabled)

# Build
flutter build apk                       # Android debug
flutter build apk --release             # Android production
flutter build appbundle --release       # Play Store
flutter build ios --release             # iOS (macOS only)

# Clean
flutter clean                           # Clean build files
flutter pub cache repair                # Repair package cache
```

## 📁 File Structure Cheat Sheet

```
lib/
├── main.dart                 → App entry, providers setup
├── theme/app_theme.dart      → Colors, text styles, theme
├── models/                   → Data classes (6 files)
├── services/                 → Business logic (2 files)
├── providers/                → State management (2 files)
├── widgets/                  → Reusable UI (7 files)
└── screens/                  → Main screens (4 files)
```

## 🎨 Theme Color Reference

```dart
AppTheme.primaryBackground    // #000000 - Black
AppTheme.cardBackground       // #1A1A1A - Charcoal
AppTheme.cardBorder           // #262626 - Light charcoal
AppTheme.primaryAccent        // #EAB308 - Yellow-500
AppTheme.hoverAccent          // #FBBF24 - Yellow-400
AppTheme.textPrimary          // #FFFFFF - White
AppTheme.textSecondary        // #9CA3AF - Gray-400
AppTheme.successColor         // #10B981 - Green-500
AppTheme.errorColor           // #EF4444 - Red-500
AppTheme.darkGray             // #374151 - Gray-700
```

## 🔑 Key Providers

### BillingProvider
```dart
// Access in any widget
final billing = context.read<BillingProvider>();
final billing = context.watch<BillingProvider>();

// Key methods
billing.addToCart(service)
billing.removeFromCart(itemId)
billing.setCustomerPhone(phone)
billing.saveNewCustomer()
billing.validateBill()
billing.saveBill()

// Key getters
billing.cart
billing.subtotal
billing.grandTotal
billing.changeToReturn
billing.pendingAmount
```

### AdminProvider
```dart
final admin = context.read<AdminProvider>();

// Authentication
admin.login(username, password)
admin.logout()
admin.changePassword(current, newPass)

// CRUD operations
admin.addService(service)
admin.updateService(service)
admin.deleteService(id)
admin.getServices()
```

## 📦 Common Widgets Usage

### CustomButton
```dart
CustomButton(
  text: 'Click Me',
  onPressed: () {},
  variant: ButtonVariant.primary,  // primary, secondary, danger, ghost
  size: ButtonSize.lg,             // sm, md, lg
  icon: Icon(Icons.add),
  fullWidth: true,
)
```

### CustomInput
```dart
CustomInput(
  label: 'Name',
  value: _name,
  onChanged: (value) => setState(() => _name = value),
  hint: 'Enter name',
  keyboardType: TextInputType.text,
  prefixIcon: Icon(Icons.person),
  errorText: _error,
)
```

### CustomCard
```dart
CustomCard(
  padding: EdgeInsets.all(16),
  onTap: () {},  // Optional
  hover: true,   // Hover effect
  child: Text('Content'),
)
```

### ServiceCard
```dart
ServiceCard(
  service: service,
  onTap: () => billing.addToCart(service),
)
```

## 💾 Storage Service

```dart
final storage = StorageService();
await storage.init();

// Services
List<Service> services = await storage.getServices();
await storage.saveServices(services);
await storage.addService(service);
await storage.updateService(service);
await storage.deleteService(id);

// Customers
Customer? customer = await storage.findCustomerByPhone(phone);
await storage.addCustomer(customer);
await storage.updateCustomer(customer);

// Settings
SalonSettings settings = await storage.getSettings();
await storage.saveSettings(settings);

// Bills
await storage.saveBill(bill);
String billNumber = await storage.getNextBillNumber();

// Reset
await storage.clearAllData();
```

## 🔐 Authentication Flow

```dart
// Login
final admin = context.read<AdminProvider>();
bool success = await admin.login('admin', 'admin123');

// Check auth
if (admin.isAuthenticated) {
  // Show admin features
}

// Logout
admin.logout();
```

## 🖨️ Printing

```dart
// In BillPreviewScreen
import 'package:printing/printing.dart';

Future<void> _printBill() async {
  final pdf = await _generatePdf();
  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}
```

## 🎯 Navigation

```dart
// Push new screen
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => AdminLoginScreen(),
    fullscreenDialog: true,
  ),
);

// Pop screen
Navigator.of(context).pop();

// Pop with result
Navigator.of(context).pop(true);

// Replace screen
Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (context) => SomeScreen()),
);
```

## 📸 Image Picker

```dart
import 'package:image_picker/image_picker.dart';
import 'dart:convert';

Future<void> _pickImage() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(source: ImageSource.gallery);
  
  if (file != null) {
    final bytes = await file.readAsBytes();
    final base64 = 'data:image/png;base64,${base64Encode(bytes)}';
    // Use base64 string
  }
}
```

## 🎨 Show Toast

```dart
void _showToast(String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError 
        ? AppTheme.errorColor 
        : AppTheme.successColor,
      duration: Duration(seconds: 2),
    ),
  );
}
```

## 💬 Show Dialog

```dart
// Confirmation
final confirm = await showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Confirm'),
    content: Text('Are you sure?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text('Cancel'),
      ),
      CustomButton(
        text: 'Confirm',
        onPressed: () => Navigator.pop(context, true),
        variant: ButtonVariant.primary,
      ),
    ],
  ),
);

if (confirm == true) {
  // Do something
}
```

## 🔢 Number Formatting

```dart
import 'package:intl/intl.dart';

// Currency
String formatted = '₹${price.toStringAsFixed(2)}';

// Date
final dateFormat = DateFormat('dd/MM/yyyy');
String date = dateFormat.format(DateTime.now());

// Time
final timeFormat = DateFormat('HH:mm');
String time = timeFormat.format(DateTime.now());
```

## 🎛️ State Management Patterns

### Consumer (Reactive)
```dart
Consumer<BillingProvider>(
  builder: (context, billing, child) {
    return Text('Total: ${billing.grandTotal}');
  },
)
```

### Provider.of (One-time read)
```dart
final billing = Provider.of<BillingProvider>(context, listen: false);
billing.addToCart(service);
```

### context.read (Recommended)
```dart
final billing = context.read<BillingProvider>();
billing.addToCart(service);
```

### context.watch (Reactive)
```dart
final billing = context.watch<BillingProvider>();
return Text('${billing.cart.length}');
```

## 🐛 Debugging

```dart
// Print debug
debugPrint('Value: $value');
print('Message');

// Assert
assert(value != null, 'Value cannot be null');

// Try-catch
try {
  await someAsyncOperation();
} catch (e) {
  debugPrint('Error: $e');
  _showToast('Operation failed', isError: true);
}
```

## 📱 Platform Checks

```dart
import 'dart:io';
import 'package:flutter/foundation.dart';

if (kIsWeb) {
  // Web specific
}

if (Platform.isAndroid) {
  // Android specific
}

if (Platform.isIOS) {
  // iOS specific
}
```

## ⚡ Performance Tips

```dart
// Const constructors (performance boost)
const Text('Static text');
const Icon(Icons.add);

// ListView.builder (efficient scrolling)
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ItemWidget(item: items[index]);
  },
)

// Keys for lists
ListView.builder(
  itemBuilder: (context, index) {
    return ItemWidget(
      key: ValueKey(items[index].id),
      item: items[index],
    );
  },
)
```

## 🔧 Useful Extensions

```dart
// Create a file: lib/utils/extensions.dart

extension StringExtensions on String {
  bool get isValidPhone => length == 10 && int.tryParse(this) != null;
  bool get isNotEmpty => trim().isNotEmpty;
}

extension DoubleExtensions on double {
  String toCurrency() => '₹${toStringAsFixed(2)}';
}

// Usage
if (phone.isValidPhone) { }
Text(price.toCurrency())
```

## 📋 Common Patterns

### Loading State
```dart
bool _isLoading = false;

Future<void> _loadData() async {
  setState(() => _isLoading = true);
  try {
    // Load data
  } finally {
    setState(() => _isLoading = false);
  }
}

// In build
if (_isLoading) {
  return Center(child: CircularProgressIndicator());
}
```

### Form Validation
```dart
String? _validateInput(String value) {
  if (value.isEmpty) return 'Required';
  if (value.length < 3) return 'Too short';
  return null;
}

// Usage
CustomInput(
  value: _value,
  onChanged: (v) => setState(() => _value = v),
  errorText: _validateInput(_value),
)
```

## 🎓 Learning Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Provider**: https://pub.dev/packages/provider
- **Cookbook**: https://flutter.dev/docs/cookbook
- **Widget Catalog**: https://flutter.dev/docs/development/ui/widgets

## 💡 Pro Tips

1. **Hot Reload**: Press `r` in terminal during debug
2. **Hot Restart**: Press `R` in terminal
3. **DevTools**: `flutter pub global activate devtools`
4. **Analyze**: `flutter analyze` - Check for issues
5. **Format**: `flutter format lib/` - Auto-format code
6. **Release Mode**: Always test in release before publishing

## 📞 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Dependencies not installing | `flutter clean && flutter pub get` |
| Build errors | `flutter clean && rm -rf build/` |
| Hot reload not working | Press `R` for hot restart |
| Widget not updating | Check `setState()` call |
| Provider not found | Check `MultiProvider` in main.dart |
| Image not loading | Check base64 format and error handling |

---

**Pro Tip**: Save this file as a bookmark for quick reference during development!
