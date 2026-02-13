import 'package:flutter/material.dart';
import '../utils/purchase_manager.dart';
import '../utils/prefs_helper.dart';
import '../models/app_data.dart';
import 'dart:convert';

class SpecialOfferDialog extends StatelessWidget {
  const SpecialOfferDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Main White Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "期間限定オファー",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<String?>(
                  future: PrefsHelper.getAppDataCache(),
                  builder: (context, snapshot) {
                    String dateText = "期間限定特別価格！";
                    if (snapshot.hasData && snapshot.data != null) {
                      try {
                        final data = AppData.fromJson(json.decode(snapshot.data!));
                        if (data.config.saleEndDate != null) {
                          final date = data.config.saleEndDate!;
                          dateText = "${date.month}月${date.day}日まで特別価格！";
                        }
                      } catch (_) {}
                    }
                    return Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
                FutureBuilder<String?>(
                  future: PrefsHelper.getAppDataCache(),
                  builder: (context, snapshot) {
                    int regularPrice = 390;
                    int salePrice = 190;
                    if (snapshot.hasData && snapshot.data != null) {
                      try {
                        final data = AppData.fromJson(json.decode(snapshot.data!));
                        regularPrice = data.config.regularPrice;
                        salePrice = data.config.salePrice;
                      } catch (_) {}
                    }

                    return Column(
                      children: [
                        // Price Section
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF9E5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFFE082), width: 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "¥$regularPrice",
                                style: const TextStyle(
                                  fontSize: 22,
                                  color: Color(0xFF94A3B8),
                                  decoration: TextDecoration.lineThrough,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Icon(Icons.chevron_right, color: Color(0xFFFFB300), size: 24),
                              const SizedBox(width: 16),
                              Text(
                                "¥$salePrice",
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        ValueListenableBuilder<bool>(
                          valueListenable: PurchaseManager.instance.isPurchasing,
                          builder: (context, isPurchasing, child) {
                            return Container(
                              width: double.infinity,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: isPurchasing ? Colors.grey.withOpacity(0.1) : Colors.orange.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: isPurchasing ? null : () async {
                                  try {
                                    await PurchaseManager.instance.buyPremium();
                                    if (context.mounted) Navigator.pop(context);
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF9800),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                  disabledBackgroundColor: Colors.orange.withOpacity(0.5),
                                ),
                                child: isPurchasing
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        "今すぐ¥$salePriceで購入",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Secondary Button
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "いいえ、結構です",
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Floating Icon
          Positioned(
            top: -45,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFCA28), Color(0xFFFF8F00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.local_offer,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
