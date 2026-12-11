import 'package:flutter/foundation.dart';
import 'package:game_city_app/data/repositories/auth_repository.dart';
import 'package:get/get.dart';
import 'package:game_city_app/core/services/storage_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsController extends GetxController {
  final box = GetStorage();
  final RxBool notificationsEnabled = true.obs;
  final RxString appVersion = ''.obs;
  final RxBool isRequestingPermission = false.obs;
  final AuthRepository _authRepository = AuthRepository();

  @override
  void onInit() {
    super.onInit();
    // Load saved setting, default to true
    notificationsEnabled.value = box.read('notifications_enabled') ?? true;
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
    } catch (e) {
      appVersion.value = '1.0.0';
    }
  }

  // bool _isStandalone() {
  //   if (!kIsWeb) return false;
  //   return web_support.isStandalone();
  // }

  // void _showIOSInstructions() {
  //   Get.dialog(
  //     AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //       title: const Text(
  //         'تفعيل الإشعارات على آيفون',
  //         textAlign: TextAlign.center,
  //         style: TextStyle(fontWeight: FontWeight.bold),
  //       ),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Text(
  //             'لتتمكن من استلام الإشعارات على جهاز الآيفون، يجب إضافة التطبيق للشاشة الرئيسية أولاً:',
  //             textAlign: TextAlign.center,
  //           ),
  //           const SizedBox(height: 20),
  //           _buildStep(1, 'اضغط على زر المشاركة (Share) في أسفل المتصفح.'),
  //           const SizedBox(height: 10),
  //           _buildStep(
  //             2,
  //             'اختر "إضافة إلى الشاشة الرئيسية" (Add to Home Screen).',
  //           ),
  //           const SizedBox(height: 10),
  //           _buildStep(
  //             3,
  //             'افتح التطبيق من الأيقونة الجديدة على شاشتك واطلب الإذن مجدداً.',
  //           ),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text('حسنًا، فهمت'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildStep(int number, String text) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       CircleAvatar(
  //         radius: 12,
  //         backgroundColor: Get.theme.colorScheme.primary,
  //         child: Text(
  //           '$number',
  //           style: const TextStyle(fontSize: 12, color: Colors.white),
  //         ),
  //       ),
  //       const SizedBox(width: 10),
  //       Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
  //     ],
  //   );
  // }

  Future<void> requestNotificationPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        notificationsEnabled.value = false;
        box.write('notifications_enabled', false);
        Get.snackbar('تنبيه', 'تم رفض إذن الإشعارات. يمكنك تفعيله من إعدادات الجهاز.');
        return;
      }

      // On Apple platforms the APNs token must be available before requesting
      // an FCM token, otherwise getToken() resolves to null.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          await FirebaseMessaging.instance.getAPNSToken();
        } catch (_) {
          // APNs is unavailable (e.g. simulator); getToken() may stay null.
        }
      }

      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await _authRepository.updateUser({'fcmToken': fcmToken});
      }

      notificationsEnabled.value = true;
      box.write('notifications_enabled', true);

      Get.snackbar('نجاح', 'تم تفعيل الإشعارات بنجاح');
    } catch (e) {
      if (kDebugMode) {
        print('Error enabling notifications: $e');
      }

      Get.snackbar('تنبيه', e.toString());
    } finally {
      isRequestingPermission.value = false;
    }
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    box.write('notifications_enabled', value);

    if (value) {
      // Subscribe to topic or enable notifications
      FirebaseMessaging.instance.subscribeToTopic('all');
    } else {
      // Unsubscribe
      FirebaseMessaging.instance.unsubscribeFromTopic('all');
    }
  }

  Future<void> openPrivacyPolicy() async {
    const url = 'https://gmaingcity.com/privacy-policy';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      Get.snackbar('خطأ', 'تعذر فتح رابط سياسة الخصوصية');
    }
  }
}
