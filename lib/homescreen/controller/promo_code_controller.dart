import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/api/api_urls.dart';
import '../../core/networkCaller/networkCaller.dart';
import '../../core/networkCaller/http_method.dart';
import '../../core/services/session_manager.dart';

class PromoCodeController extends GetxController {
  // ─────────────── Route Arguments ───────────────
  late final String email;
  late final String videoId;

  // ─────────────── UI States ───────────────
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // ─────────────── Coupon Data ───────────────
  final RxString promoCode = ''.obs;
  final RxString source = ''.obs;
  final RxString discountValue = ''.obs;
  final RxString discountType = ''.obs;
  final RxString expiredAt = ''.obs;
  final RxString formattedExpiry = ''.obs;
  final RxInt remainingDays = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    email = args['email']?.toString() ?? '';
    videoId = args['videoId']?.toString() ?? '';
    _generateCoupon();
  }

  // ═══════════════════════════════════════════════
  //  API Call
  // ═══════════════════════════════════════════════

  Future<void> _generateCoupon() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      final networkCaller = Get.find<NetworkCaller>();

      final response = await networkCaller.request(
        url: ApiUrls.generateCoupon,
        method: HttpMethod.post,
        body: {'email': email, 'videoId': videoId},
      );

      if (response.success) {
        final data = response.data as Map<String, dynamic>;
        debugPrint('🎫 Coupon API raw response: $data');
        final couponData = data['data'] ?? data;
        _handleCouponResponse(
          couponData is Map<String, dynamic> ? couponData : data,
        );
      } else {
        debugPrint('❌ Coupon API failed: ${response.message}');
        _setError(response.message ?? 'Failed to generate coupon.');
      }
    } catch (e) {
      debugPrint('💥 Coupon API exception: $e');
      _setError('An unexpected error occurred: $e');
    }
  }

  Future<void> _handleCouponResponse(Map<String, dynamic> data) async {
    promoCode.value = data['promoCode']?.toString() ?? '';
    source.value = data['source']?.toString() ?? '';
    discountValue.value = data['discountValue']?.toString() ?? '';
    discountType.value = data['discountType']?.toString() ?? '';
    expiredAt.value = data['expiredAt']?.toString() ?? '';

    // Format expiry date
    if (expiredAt.value.isNotEmpty) {
      try {
        final date = DateTime.parse(expiredAt.value);
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        formattedExpiry.value =
            '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';

        // Calculate remaining days (date-only, ignoring time)
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        final expiryDate = DateTime(date.year, date.month, date.day);
        final diff = expiryDate.difference(todayDate).inDays;
        remainingDays.value = diff < 0 ? 0 : diff;
      } catch (_) {
        formattedExpiry.value = expiredAt.value;
      }
    }

    // Persist coupon data locally for Profile screen
    final session = Get.find<SessionManager>();
    await session.setCouponData({
      'promoCode': promoCode.value,
      'source': source.value,
      'discountType': discountType.value,
      'discountValue': discountValue.value,
      'expiredAt': expiredAt.value,
    });

    isLoading.value = false;
  }

  void _setError(String message) {
    hasError.value = true;
    errorMessage.value = message;
    isLoading.value = false;
  }

  /// Retry generating the coupon.
  void retry() {
    _generateCoupon();
  }

  /// Build the discount info string, e.g. "Get 50 BDT OFF on LYFT"
  String get discountInfo {
    if (discountValue.value.isEmpty) return '';
    return 'Get ${discountValue.value} ${discountType.value} OFF on ${source.value}';
  }

  void copyToClipboard() {
    Clipboard.setData(ClipboardData(text: promoCode.value));
    Get.snackbar(
      "Success",
      "Promo code copied to clipboard!",
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
