import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../data/report_repository.dart';
import '../../../core/utils/currency_formatter.dart';
// Pastikan path ini sesuai dengan file IapService yang Anda buat
import '../../../core/services/iap_service.dart'; 

part 'report_controller.g.dart';

// ==========================================
// 1. FILTER TANGGAL
// ==========================================
class ReportFilter {
  final DateTime startDate;
  final DateTime endDate;
  ReportFilter({required this.startDate, required this.endDate});
}

@riverpod
class ReportFilterState extends _$ReportFilterState {
  @override
  ReportFilter build() {
    final now = DateTime.now();
    return ReportFilter(
      startDate: DateTime(now.year, now.month, 1),
      endDate: now,
    );
  }
  void setRange(DateTime start, DateTime end) {
    state = ReportFilter(startDate: start, endDate: end);
  }
}

// ==========================================
// 2. DATA LAPORAN & TOTAL
// ==========================================
@riverpod
Future<List<TransactionReportItem>> reportData(ReportDataRef ref) async {
  final filter = ref.watch(reportFilterStateProvider);
  final repository = ref.watch(reportRepositoryProvider);
  return repository.getReportByDateRange(filter.startDate, filter.endDate);
}

@riverpod
Future<double> reportTotal(ReportTotalRef ref) async {
  final transactions = await ref.watch(reportDataProvider.future);
  double total = 0.0;
  for (final item in transactions) total += item.amount;
  return total;
}

// ==========================================
// 3. CONTROLLER PEMBAYARAN (LANGGANAN)
// ==========================================
@riverpod
class ReportPaymentController extends _$ReportPaymentController {
  late final IapService _iapService;
  StreamSubscription? _subscription;

  @override
  bool build() {
    _iapService = IapService();
    _iapService.initialize();

    // 1. Dengarkan update pembelian dari Service
    _subscription = _iapService.purchaseSuccessStream.listen((isSuccess) {
      if (isSuccess) {
        state = true; // Langganan Aktif -> Buka Fitur
      }
    });

    // 2. Cek apakah user masih punya langganan aktif (Restore)
    _iapService.restorePurchases();

    // Cleanup saat widget dihancurkan
    ref.onDispose(() {
      _subscription?.cancel();
      _iapService.dispose();
    });

    return false; // Default: Terkunci
  }

  /// Fungsi untuk memicu proses beli/langganan ke Google Play
  Future<void> buyPremiumFeature() async {
    await _iapService.buyPremium();
  }
}

// ==========================================
// 4. PDF GENERATOR (Group by Category)
// ==========================================
@riverpod
class PdfController extends _$PdfController {
  @override
  void build() {}

  Future<void> generateAndDownloadPdf(
    List<TransactionReportItem> data, 
    DateTime start, 
    DateTime end, 
    double totalIncome
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final fontBold = await PdfGoogleFonts.nunitoBold();
    final dateFormat = DateFormat('dd MMM yyyy');

    // 1. Kelompokkan Data berdasarkan Kategori
    final Map<String, List<TransactionReportItem>> groupedData = {};
    for (var item in data) {
      if (!groupedData.containsKey(item.categoryName)) {
        groupedData[item.categoryName] = [];
      }
      groupedData[item.categoryName]!.add(item);
    }

    // 2. Buat Halaman PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        // HEADER
        header: (context) => pw.Column(
          children: [
             pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Laporan Keuangan", style: pw.TextStyle(font: fontBold, fontSize: 24)),
                  pw.Text("Educapay", style: pw.TextStyle(font: fontBold, color: PdfColors.blue)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text("Periode: ${dateFormat.format(start)} - ${dateFormat.format(end)}", style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700)),
              pw.Divider(),
          ]
        ),
        // FOOTER
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Dicetak: ${dateFormat.format(DateTime.now())}", style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey)),
            pw.Text("Hal ${context.pageNumber}/${context.pagesCount}", style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey)),
          ]
        ),
        // KONTEN
        build: (pw.Context context) {
          List<pw.Widget> widgets = [];
          
          // Loop per kategori
          groupedData.forEach((category, items) {
            double subTotal = items.fold(0, (sum, item) => sum + item.amount);
            
            // Judul Kategori
            widgets.add(pw.Container(
               margin: const pw.EdgeInsets.only(top: 12, bottom: 4),
               padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
               decoration: const pw.BoxDecoration(color: PdfColors.blue50),
               child: pw.Text(category, style: pw.TextStyle(font: fontBold, fontSize: 12, color: PdfColors.blue800))
            ));
            
            // Tabel Transaksi
            widgets.add(pw.TableHelper.fromTextArray(
              context: context,
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue600),
              cellStyle: pw.TextStyle(font: font, fontSize: 9),
              headers: ['Tanggal', 'Nama Siswa', 'Nominal'],
              data: items.map((item) => [
                dateFormat.format(item.date),
                item.studentName,
                CurrencyFormatter.format(item.amount),
              ]).toList(),
            ));
            
            // Subtotal
            widgets.add(pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(top: 2),
                child: pw.Text("Subtotal: ${CurrencyFormatter.format(subTotal)}", style: pw.TextStyle(font: fontBold, fontSize: 9))
              )
            ));
          });
          
          // Grand Total
          widgets.add(pw.SizedBox(height: 20));
          widgets.add(pw.Divider());
          widgets.add(pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text("TOTAL PEMASUKAN: ${CurrencyFormatter.format(totalIncome)}", style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.green800))
            ));
          return widgets;
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Keuangan.pdf',
    );
  }
}