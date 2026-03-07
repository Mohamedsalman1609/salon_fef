import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class BillPreviewScreen extends StatelessWidget {
  final Bill bill;

  const BillPreviewScreen({Key? key, required this.bill}) : super(key: key);

  Future<void> _printBill(BuildContext context) async {
    final pdf = await _generatePdf();
    
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<pw.Document> _generatePdf() async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'PREMIUM GENTS SALON',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Premium Male Grooming',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),
              
              // Bill details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Bill #: ${bill.billNumber}'),
                  pw.Text(dateFormat.format(bill.date)),
                ],
              ),
              
              if (bill.customer != null) ...[
                pw.SizedBox(height: 8),
                pw.Text('Customer: ${bill.customer!.name}'),
                pw.Text('Phone: ${bill.customer!.phone}'),
              ],
              
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              
              // Items
              ...bill.items.map((item) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                            child: pw.Text(
                              item.serviceName,
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                          pw.Text('₹${item.total.toStringAsFixed(2)}'),
                        ],
                      ),
                      pw.Text(
                        '  ₹${item.price.toStringAsFixed(0)} × ${item.quantity}  |  Staff: ${item.staffName}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                );
              }).toList(),
              
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              
              // Summary
              _buildPdfRow('Subtotal', '₹${bill.subtotal.toStringAsFixed(2)}'),
              
              if (bill.discount > 0) ...[
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Discount (${bill.discount.toStringAsFixed(0)}%)',
                  '-₹${((bill.subtotal * bill.discount) / 100).toStringAsFixed(2)}',
                ),
              ],
              
              if (bill.gstEnabled) ...[
                pw.SizedBox(height: 4),
                _buildPdfRow('GST', '₹${bill.gstAmount.toStringAsFixed(2)}'),
              ],
              
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 4),
              
              _buildPdfRow(
                'GRAND TOTAL',
                '₹${bill.total.toStringAsFixed(2)}',
                bold: true,
              ),
              
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 8),
              
              // Payment
              pw.Text('Payment Details:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              if (bill.cashPaid > 0)
                _buildPdfRow('Cash', '₹${bill.cashPaid.toStringAsFixed(2)}'),
              if (bill.upiPaid > 0)
                _buildPdfRow('UPI', '₹${bill.upiPaid.toStringAsFixed(2)}'),
              
              if (bill.change > 0) ...[
                pw.SizedBox(height: 4),
                _buildPdfRow('Change Returned', '₹${bill.change.toStringAsFixed(2)}'),
              ],
              
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 8),
              
              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank you for visiting!',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Come again!',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  pw.Widget _buildPdfRow(String label, String value, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Bill Preview'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _printBill(context),
            tooltip: 'Print',
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 300,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'PREMIUM GENTS SALON',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Premium Male Grooming',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                
                // Bill details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bill #: ${bill.billNumber}'),
                    Text(dateFormat.format(bill.date)),
                  ],
                ),
                
                if (bill.customer != null) ...[
                  const SizedBox(height: 8),
                  Text('Customer: ${bill.customer!.name}'),
                  Text('Phone: ${bill.customer!.phone}'),
                ],
                
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                
                // Items
                ...bill.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.serviceName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Text(
                              '₹${item.total.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.black),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '  ₹${item.price.toStringAsFixed(0)} × ${item.quantity}  |  Staff: ${item.staffName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                
                // Summary
                _buildRow('Subtotal', '₹${bill.subtotal.toStringAsFixed(2)}'),
                
                if (bill.discount > 0) ...[
                  const SizedBox(height: 4),
                  _buildRow(
                    'Discount (${bill.discount.toStringAsFixed(0)}%)',
                    '-₹${((bill.subtotal * bill.discount) / 100).toStringAsFixed(2)}',
                    color: Colors.red,
                  ),
                ],
                
                if (bill.gstEnabled) ...[
                  const SizedBox(height: 4),
                  _buildRow('GST', '₹${bill.gstAmount.toStringAsFixed(2)}'),
                ],
                
                const SizedBox(height: 8),
                const Divider(thickness: 2),
                const SizedBox(height: 4),
                
                _buildRow(
                  'GRAND TOTAL',
                  '₹${bill.total.toStringAsFixed(2)}',
                  bold: true,
                ),
                
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                
                // Payment
                const Text(
                  'Payment Details:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                if (bill.cashPaid > 0)
                  _buildRow('Cash', '₹${bill.cashPaid.toStringAsFixed(2)}'),
                if (bill.upiPaid > 0)
                  _buildRow('UPI', '₹${bill.upiPaid.toStringAsFixed(2)}'),
                
                if (bill.change > 0) ...[
                  const SizedBox(height: 4),
                  _buildRow(
                    'Change Returned',
                    '₹${bill.change.toStringAsFixed(2)}',
                    color: Colors.green,
                  ),
                ],
                
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                
                // Footer
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Thank you for visiting!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        'Come again!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Print Bill',
                  onPressed: () => _printBill(context),
                  variant: ButtonVariant.primary,
                  size: ButtonSize.lg,
                  fullWidth: true,
                  icon: const Icon(Icons.print, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  variant: ButtonVariant.secondary,
                  size: ButtonSize.lg,
                  fullWidth: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool bold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color ?? Colors.black,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color ?? Colors.black,
          ),
        ),
      ],
    );
  }
}
