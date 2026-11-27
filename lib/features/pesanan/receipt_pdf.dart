import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReceiptPdf {
  static Future<void> printOrder(
    SupabaseClient client,
    Map<String, dynamic> order,
  ) async {
    final document = await _build(client, order);
    await Printing.layoutPdf(
      name: 'Nota-${order['kode']}.pdf',
      onLayout: (_) => document.save(),
    );
  }

  static Future<void> shareOrder(
    SupabaseClient client,
    Map<String, dynamic> order,
  ) async {
    final document = await _build(client, order);
    await Printing.sharePdf(
      bytes: await document.save(),
      filename: 'Nota-${order['kode']}.pdf',
    );
  }

  static Future<pw.Document> _build(
    SupabaseClient client,
    Map<String, dynamic> order,
  ) async {
    final items = await client
        .from('order_items')
        .select('nama, qty, harga')
        .eq('order_id', order['id'])
        .order('id');
    final document = pw.Document();
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    document.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    'INTELFRESH',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text('Nota ${order['kode']}'),
                  pw.Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(
                      DateTime.parse(order['created_at'] as String).toLocal(),
                    ),
                  ),
                ],
              ),
            ),
            pw.Divider(),
            pw.Text(order['nama_penerima'] as String),
            pw.Text(order['alamat'] as String),
            pw.Divider(),
            for (final item in items)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text('${item['nama']} x${item['qty']}'),
                    ),
                    pw.Text(currency.format(
                      (item['harga'] as num).toInt() *
                          (item['qty'] as num).toInt(),
                    )),
                  ],
                ),
              ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  currency.format((order['total'] as num).toInt()),
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
            pw.SizedBox(height: 18),
            pw.Center(child: pw.Text('Metode pembayaran: Bayar di tempat')),
            pw.Center(child: pw.Text('Terima kasih sudah berbelanja')),
          ],
        ),
      ),
    );
    return document;
  }
}
