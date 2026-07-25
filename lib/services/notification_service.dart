// lib/services/notification_service.dart
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/screens/chat_screen.dart'; // adjust path

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Runs in a separate isolate when the app is fully killed/backgrounded.
  // No UI work here — the OS shows the notification automatically for
  // FCM "notification" payloads even without this handler doing anything,
  // but this is required to register the handler.
}

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

 Future<void> init() async {
  await _fcm.requestPermission(alert: true, badge: true, sound: true);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosInit = DarwinInitializationSettings();
  await _localNotifications.initialize(
    const InitializationSettings(android: androidInit, iOS: iosInit),
    onDidReceiveNotificationResponse: _onNotificationTap,
  );

  // Chat messages channel
  const chatChannel = AndroidNotificationChannel(
    'chat_messages',
    'Chat Messages',
    description: 'Notifications for new chat messages',
    importance: Importance.high,
  );

  // General activity channel (tags, likes, comments, etc.)
  const generalChannel = AndroidNotificationChannel(
    'general_notifications',
    'Activity',
    description: 'Tags, likes, comments, and other activity',
    importance: Importance.high,
  );

  final androidPlugin = _localNotifications
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.createNotificationChannel(chatChannel);
  await androidPlugin?.createNotificationChannel(generalChannel);

  await _saveTokenToFirestore();
  _fcm.onTokenRefresh.listen((_) => _saveTokenToFirestore());

  FirebaseMessaging.onMessage.listen((message) {
    final notification = message.notification;
    if (notification == null) return;

    final type = message.data['type'] ?? 'chat';
    final channelId = type == 'tag' ? 'general_notifications' : 'chat_messages';
    final channelName = type == 'tag' ? 'Activity' : 'Chat Messages';

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: _encodePayload(message.data),
    );
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    _navigateFromData(message.data);
  });

  final initialMessage = await _fcm.getInitialMessage();
  if (initialMessage != null) {
    _navigateFromData(initialMessage.data);
  }
}

String _encodePayload(Map<String, dynamic> data) {
  final type = data['type'] ?? 'chat';
  if (type == 'tag' || type == 'like' || type == 'comment') {
    return '$type|${data['postId'] ?? ''}';
  }
  return 'chat|${data['chatId'] ?? ''}';
}

void _onNotificationTap(NotificationResponse response) {
  final payload = response.payload;
  if (payload == null) return;
  final parts = payload.split('|');
  if (parts.length != 2) return;

  _navigateFromData({'type': parts[0], parts[0] == 'tag' ? 'postId' : 'chatId': parts[1]});
}

Future<void> _navigateFromData(Map<String, dynamic> data) async {
   final type = data['type'] ?? 'chat';

  if (type == 'tag' || type == 'like' || type == 'comment') {
    final postId = data['postId'] as String?;
    if (postId == null || postId.isEmpty) return;

    final doc = await FirebaseFirestore.instance.collection('posts').doc(postId).get();
    if (!doc.exists) {
      Get.snackbar('Unavailable', 'This post no longer exists');
      return;
    }

    final post = PostModel.fromMap(doc.data() as Map<String, dynamic>);
    Get.to(() => PostView(post: post));
  
  } else {
    final chatId = data['chatId'] as String?;
    if (chatId == null || chatId.isEmpty) return;

    // Fetch the other participant's info so the chat header displays correctly
    final myId = Get.find<UserController>().user.value?.id;
    final participants = chatId.split('_');
    final friendId = participants.firstWhere((id) => id != myId, orElse: () => '');

    String friendName = '';
    String friendImage = '';
    if (friendId.isNotEmpty) {
      final friendDoc = await FirebaseFirestore.instance.collection('users').doc(friendId).get();
      if (friendDoc.exists) {
        final data = friendDoc.data() as Map<String, dynamic>;
        friendName = data['full_name'] ?? '';
        friendImage = data['profile_image'] ?? '';
      }
    }

    Get.to(() => ChatScreen(chatId: chatId, friendName: friendName, friendImage: friendImage));
  }
}

Future<void> _saveTokenToFirestore() async {
  try {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final apnsToken = await _fcm.getAPNSToken();
      if (apnsToken == null) {
        debugPrint('⚠️ No APNs token available — skipping FCM token save');
        return;
      }
    }

    final settings = await _fcm.getNotificationSettings();
    debugPrint('🔔 Notification permission status: ${settings.authorizationStatus}');

    final token = await _fcm.getToken();
    debugPrint('🔑 FCM token: $token');

    final userId = Get.find<UserController>().user.value?.id;
    debugPrint('👤 Saving token for user: $userId');

    if (token == null || userId == null) {
      debugPrint('❌ Cannot save token — token or userId is null');
      return;
    }

    await FirebaseFirestore.instance.collection('users').doc(userId).set(
      {'fcm_token': token},
      SetOptions(merge: true),
    );
    debugPrint('✅ FCM token saved successfully');
  } catch (e) {
    debugPrint('❌ Could not save FCM token: $e');
  }
}


  void _navigateToChat(Map<String, dynamic> data) {
    final chatId = data['chatId'] as String?;
    if (chatId == null) return;
    Get.to(() => ChatScreen(chatId: chatId, friendName: '', friendImage: ''));
  }
}