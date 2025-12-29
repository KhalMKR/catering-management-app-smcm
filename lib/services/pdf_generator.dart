import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../models/booking_model.dart';
import '../models/client_model.dart';
import '../models/booking_item_model.dart';

class PdfGenerator {
  static Future<void> generateAndOpen({
    required Booking booking,
    required Client client,
    required List<BookingItem> items,
    required Map<String, String> itemNames,
    required Map<String, double> itemPrices,
    required bool isReceipt,
  }) async {
    final pdf = pw.Document();
    final themeColor = PdfColors.orange400;

    // Calculate total
    double totalAmount = 0;
    for (var item in items) {
      final price = itemPrices[item.menuItemsId] ?? 0.0;
      totalAmount += price * item.quantity;
    }
    // Fallback if calculation yields 0
    if (totalAmount == 0) totalAmount = booking.totalPrice;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(isReceipt ? "RECEIPT" : "INVOICE",
                      style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: themeColor)),
                  pw.Text(
                      "${isReceipt ? 'REC' : 'INV'}-${booking.id?.substring(0, 8).toUpperCase() ?? '000'}",
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("Chung.Co Catering",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text("Rumah Abu Zhar Test Khalish"),
                  pw.Text("98430, Kuching,Sarawak"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // Client Info & Date
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Bill To:",
                        style: pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey700)),
                    pw.Text(client.name,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(client.phoneNo),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text("Event Date: ${booking.eventDate}"),
                    pw.Text("Event: ${booking.eventName}"),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Items Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              // Header Row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text("Item",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text("Qty",
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text("Price",
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text("Total",
                          textAlign: pw.TextAlign.right,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                ],
              ),
              // Data Rows
              ...items.map((item) {
                final price = itemPrices[item.menuItemsId] ?? 0.0;
                final lineTotal = price * item.quantity;

                // Name Resolution
                String displayName = item.customItemName ?? '';
                if (displayName.isEmpty || displayName == 'Unknown Item') {
                  displayName = itemNames[item.menuItemsId] ?? "Unknown Item";
                }

                return pw.TableRow(
                  children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(displayName)),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text("${item.quantity}",
                            textAlign: pw.TextAlign.center)),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(price.toStringAsFixed(2),
                            textAlign: pw.TextAlign.right)),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(lineTotal.toStringAsFixed(2),
                            textAlign: pw.TextAlign.right)),
                  ],
                );
              }).toList(),
            ],
          ),
          pw.SizedBox(height: 10),

          // Total Section
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text("Total Amount:  ", style: const pw.TextStyle(fontSize: 14)),
              pw.Text("RM ${totalAmount.toStringAsFixed(2)}",
                  style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: themeColor)),
            ],
          ),
          pw.Spacer(),
          pw.Divider(),
          pw.Center(
              child: pw.Text("Thank you for your business!",
                  style: const pw.TextStyle(color: PdfColors.grey))),
        ],
      ),
    );

    // Save Logic
    final output = await getApplicationDocumentsDirectory();
    final fileName = "${isReceipt ? 'receipt' : 'invoice'}_${booking.id}.pdf";
    final file = File("${output.path}/$fileName");
    await file.writeAsBytes(await pdf.save());

    // Open Logic
    await OpenFile.open(file.path);
  }
}