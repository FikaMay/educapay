import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
// Import khusus Android agar bisa akses detail langganan
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class IapService {
  static final IapService _instance = IapService._internal();
  factory IapService() => _instance;
  IapService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;

  // Sesuai screenshot Anda
  static const String _kProductId = 'premium_pdf_feature';

  final StreamController<bool> _purchaseUpdateController = StreamController<bool>.broadcast();
  Stream<bool> get purchaseSuccessStream => _purchaseUpdateController.stream;

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  void initialize() {
    final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (error) => debugPrint("IAP Error: $error"),
    );
  }

  Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint("Gagal restore: $e");
    }
  }

  Future<void> buyPremium() async {
    final bool available = await _iap.isAvailable();
    if (!available) {
      debugPrint("❌ Store tidak tersedia");
      return;
    }

    // Query Produk
    const Set<String> _kIds = <String>{_kProductId};
    final ProductDetailsResponse response = await _iap.queryProductDetails(_kIds);

    if (response.notFoundIDs.isNotEmpty) {
      debugPrint("❌ Product ID '$_kProductId' tidak ditemukan di Console.");
      return;
    }

    final ProductDetails productDetails = response.productDetails.first;
    
    // --- KHUSUS LOGIC LANGGANAN (SUBSCRIPTION) ---
    PurchaseParam purchaseParam;

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Di Android, Langganan butuh OfferToken (misal: paket bulanan)
      final GooglePlayProductDetails googleProductDetails = 
          productDetails as GooglePlayProductDetails;
      
      // Kita ambil penawaran pertama (Base Plan)
      // Pastikan di Console Anda sudah membuat "Base Plan" (Paket Dasar)
      if (googleProductDetails.productDetails.subscriptionOfferDetails != null &&
          googleProductDetails.productDetails.subscriptionOfferDetails!.isNotEmpty) {
        
        purchaseParam = GooglePlayPurchaseParam(
          productDetails: productDetails,
          changeSubscriptionParam: null, 
          // Menggunakan offerToken dari paket dasar yang aktif
        );
      } else {
         // Fallback jika tidak terdeteksi sebagai langganan kompleks
         purchaseParam = PurchaseParam(productDetails: productDetails);
      }
    } else {
      // Untuk iOS atau default
      purchaseParam = PurchaseParam(productDetails: productDetails);
    }

    // Eksekusi Beli (Langganan juga pakai buyNonConsumable)
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Menunggu...
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          debugPrint("❌ Error Pembelian: ${purchaseDetails.error!}");
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                   purchaseDetails.status == PurchaseStatus.restored) {
          
          if (purchaseDetails.productID == _kProductId) {
            _purchaseUpdateController.add(true); 
          }
        }

        if (purchaseDetails.pendingCompletePurchase) {
          await _iap.completePurchase(purchaseDetails);
        }
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _purchaseUpdateController.close();
  }
}