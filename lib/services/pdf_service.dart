import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../models/product_history.dart';
import '../services/firebase_service.dart';

class PDFService {
  static Future<Uint8List> generateInventoryReport() async {
    final pdf = pw.Document();
    final products = await FirebaseService.getProducts();
    final stats = await FirebaseService.getInventoryStats();
    final history = await FirebaseService.getProductHistory(limit: 20);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(),
            pw.SizedBox(height: 20),
            _buildSummarySection(stats),
            pw.SizedBox(height: 20),
            _buildProductsTable(products),
            pw.SizedBox(height: 20),
            _buildHistorySection(history),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Inventory Management Report',
          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Generated on: ${DateTime.now().toString().split('.')[0]}',
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
        ),
        pw.Divider(thickness: 2),
      ],
    );
  }

  static pw.Widget _buildSummarySection(Map<String, dynamic> stats) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Summary',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildStatCard('Total Products', stats['totalProducts'].toString()),
            _buildStatCard('Total Value', '\$${stats['totalValue'].toStringAsFixed(2)}'),
            _buildStatCard('Low Stock', stats['lowStockCount'].toString()),
            _buildStatCard('Out of Stock', stats['outOfStockCount'].toString()),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildStatCard(String title, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildProductsTable(List<Product> products) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Product Details',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _buildTableCell('Name', isHeader: true),
                _buildTableCell('Category', isHeader: true),
                _buildTableCell('Quantity', isHeader: true),
                _buildTableCell('Price', isHeader: true),
                _buildTableCell('Total Value', isHeader: true),
              ],
            ),
            ...products.map((product) => pw.TableRow(
              children: [
                _buildTableCell(product.name),
                _buildTableCell(product.category),
                _buildTableCell(product.quantity.toString()),
                _buildTableCell('\$${product.price.toStringAsFixed(2)}'),
                _buildTableCell('\$${(product.price * product.quantity).toStringAsFixed(2)}'),
              ],
            )),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _buildHistorySection(List<ProductHistory> history) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Recent Activity',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _buildTableCell('Product', isHeader: true),
                _buildTableCell('Action', isHeader: true),
                _buildTableCell('Date', isHeader: true),
              ],
            ),
            ...history.take(10).map((item) => pw.TableRow(
              children: [
                _buildTableCell(item.productName),
                _buildTableCell(item.action.toUpperCase()),
                _buildTableCell('${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year}'),
              ],
            )),
          ],
        ),
      ],
    );
  }

  static Future<void> downloadReport() async {
    final pdfData = await generateInventoryReport();
    await Printing.sharePdf(
      bytes: pdfData,
      filename: 'inventory_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  static Future<String> saveReportToFile() async {
    final pdfData = await generateInventoryReport();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/inventory_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(pdfData);
    return file.path;
  }
}

