import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📩 Background message: ${message.notification?.title}');
}

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static Future<void> initialize() async {
    try {
      print('🔄 Initializing Firebase Messaging...');

      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      print('✅ Notification permission: ${settings.authorizationStatus}');

      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📩 Got a message in foreground!');
        print('Title: ${message.notification?.title}');
        print('Body: ${message.notification?.body}');
      });

      String? token = await _firebaseMessaging.getToken();
      print('🔑 FCM Token: $token');

      if (token == null) {
        print(
            '⚠️ FCM Token is null - this is expected on emulators without Google Play Services');
      }

      print('✅ Firebase Messaging initialized successfully!');
    } catch (e) {
      print('❌ Error initializing Firebase Messaging: $e');
    }
  }

  static void showDailyRecipeNotification(
      BuildContext context, VoidCallback onTap) {
    print('📲 Daily recipe notification triggered!');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.restaurant_menu, color: Colors.white, size: 28),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '🍽️ Recipe of the Day!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap VIEW to discover today\'s amazing recipe!',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: Colors.white,
          onPressed: onTap,
        ),
        backgroundColor: Colors.orange.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static void showNotificationScheduled(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.notifications_active,
            size: 56, color: Colors.orange),
        title: const Text('Daily Reminder Set! ✅'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'You will receive a daily notification at:',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              '10:00 AM',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange),
            ),
            SizedBox(height: 12),
            Text(
              'Every day to discover the Recipe of the Day! 🍽️',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('GOT IT'),
          ),
        ],
      ),
    );
  }
}
