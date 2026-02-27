import 'dart:convert';
import 'package:get/get.dart';
import '../../approut.dart';
import '../../core/services/session_manager.dart';

class ProfileController extends GetxController {
  // ─────────────── User Info ───────────────
  var userName = ''.obs;
  var profilePhoto = ''.obs;
  var joinDate = ''.obs;

  // ─────────────── Registered Email ───────────────
  var registeredEmail = ''.obs;

  // ─────────────── Coupon Data ───────────────
  var promoCode = ''.obs;
  var promoSource = ''.obs;
  var promoDiscountValue = ''.obs;
  var promoDiscountType = ''.obs;
  var promoExpiredAt = ''.obs;
  var promoFormattedExpiry = ''.obs;
  var promoStatus = ''.obs; // "Active" or "Expired"
  var hasCoupon = false.obs;
  var promoDiscountInfo = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _loadCouponData();
  }

  void _loadUserInfo() {
    final session = Get.find<SessionManager>();

    userName.value = session.userName ?? 'User';
    profilePhoto.value = session.profilePhoto ?? '';

    // Registered email from Watch Video flow
    registeredEmail.value = session.registeredEmail ?? '';

    // Format createdAt → "Member since 19 February 2026"
    String? createdAt = session.createdAt;
    if ((createdAt == null || createdAt.isEmpty) && session.userData != null) {
      try {
        final userMap = jsonDecode(session.userData!) as Map<String, dynamic>;
        createdAt = userMap['createdAt']?.toString();
      } catch (_) {}
    }
    if (createdAt != null && createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(createdAt);
        const months = [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December',
        ];
        joinDate.value =
            'Member since ${date.day} ${months[date.month - 1]} ${date.year}';
      } catch (_) {
        joinDate.value = '';
      }
    }
  }

  void _loadCouponData() {
    final session = Get.find<SessionManager>();
    final coupon = session.couponData;

    if (coupon == null) {
      hasCoupon.value = false;
      return;
    }

    hasCoupon.value = true;
    promoCode.value = coupon['promoCode']?.toString() ?? '';
    promoSource.value = coupon['source']?.toString() ?? '';
    promoDiscountValue.value = coupon['discountValue']?.toString() ?? '';
    promoDiscountType.value = coupon['discountType']?.toString() ?? '';
    promoExpiredAt.value = coupon['expiredAt']?.toString() ?? '';

    // Discount info string
    if (promoDiscountValue.value.isNotEmpty) {
      promoDiscountInfo.value =
          '${promoDiscountValue.value} ${promoDiscountType.value} OFF – ${promoSource.value}';
    }

    // Format expiry + determine status
    if (promoExpiredAt.value.isNotEmpty) {
      try {
        final date = DateTime.parse(promoExpiredAt.value);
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
        promoFormattedExpiry.value =
            '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';

        // Status: Active or Expired
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        final expiryDate = DateTime(date.year, date.month, date.day);
        promoStatus.value = todayDate.isAfter(expiryDate)
            ? 'Expired'
            : 'Active';
      } catch (_) {
        promoFormattedExpiry.value = promoExpiredAt.value;
        promoStatus.value = 'Unknown';
      }
    }
  }

  void changeUserInfo() {
    Get.toNamed(AppRoute.changeName);
  }

  void changePassword() {
    Get.toNamed(AppRoute.changePassword);
  }
}
