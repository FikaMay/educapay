import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/payment_repository.dart';

class PaymentBottomSheet extends ConsumerStatefulWidget {
  final BillWithCategory billItem;

  const PaymentBottomSheet({super.key, required this.billItem});

  @override
  ConsumerState<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends ConsumerState<PaymentBottomSheet> {
  late TextEditingController _amountController;
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Otomatis isi dengan sisa tagihan
    final sisa = widget.billItem.bill.totalAmount - widget.billItem.bill.paidAmount;
    // Trik: Convert ke int dulu biar gak ada .0 di belakang kalau bulat
    _amountController = TextEditingController(text: sisa.toInt().toString());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _processPayment() async {
  final amount = double.tryParse(_amountController.text) ?? 0;
  if (amount <= 0) return;

  setState(() => _isLoading = true);

  final result = await ref.read(paymentRepositoryProvider).payBill(
        billId: widget.billItem.bill.id,
        amount: amount,
        note: _noteController.text,
      );

  setState(() => _isLoading = false);

  if (!mounted) return;

  if (result != null) {
    // ERROR
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result),
        backgroundColor: AppColors.error,
      ),
    );
  } else {
    // SUKSES
    context.pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Pembayaran Berhasil! 🎉"),
        backgroundColor: AppColors.success,
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    final sisa = widget.billItem.bill.totalAmount - widget.billItem.bill.paidAmount;

    return Padding(
      // Padding bottom supaya naik saat keyboard muncul
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Bayar Tagihan",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text("Pembayaran untuk: ${widget.billItem.category.name}"),
          const SizedBox(height: 20),
          
          // Info Sisa
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.accent),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Sisa Tagihan:"),
                Text(
                  CurrencyFormatter.format(sisa),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Input Nominal
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              labelText: "Nominal Bayar",
              prefixText: "Rp ",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Input Catatan
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: "Catatan (Opsional)",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.note_alt_outlined),
            ),
          ),
          const SizedBox(height: 24),

          // Tombol Aksi
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("PROSES PEMBAYARAN", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}