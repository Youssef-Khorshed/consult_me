import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:consult_me/core/navigation/navigation_service.dart';
import 'package:consult_me/features/call/data/models/my_call_model.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import '../../features/call/data/datasources/call_remote_datasource.dart';
import '../../patient/auth/presentation/views/screens/login/data/repo/update_device_token_repo_impl.dart';
import '../services/local_services.dart';
import 'package:consult_me/core/Network/local/secure_storage.dart';

/// Comprehensive notification service handling Firebase Cloud Messaging (FCM),
/// local notifications, and push notifications with various notification types.
class NotificationService {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService.instance() => _instance;

  static final AwesomeNotifications _awesomeNotifications =
      AwesomeNotifications();
  static const String _channelKey = 'basic_channel';
  static const String _channelGroupKey = 'basic_channel';
  static const String _projectId = 'estasherny-43801';
  static const String _bigPictureChannelKey = 'big_picture_channel';
  static const String _progressChannelKey = 'progress_channel';
  static const String _actionChannelKey = 'action_channel';
  static const String _pendingCallKey = 'pending_call';
  static bool _initialized = false;

  /// Initialize Firebase and notification services
  Future<void> init() async {
    if (_initialized) return;
    // Initialize Awesome Notifications with multiple channels
    await _initializeAwesomeNotifications();

    // Request notification permissions
    await _requestPermission();

    // Set up Firebase Messaging handlers (top-level background handler is also registered in main)
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    // log("FCM TOKEN. ${await FirebaseMessaging.instance.getToken()}");

    // Handle notifications when app is terminated
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      await _setPendingCallFromMessage(initialMessage);
    }

    // Listen for token refresh
    _listenForTokenRefresh();

    // Start listening for notification interactions
    await _startListeningNotificationEvents();
    _initialized = true;
  }

  /// Initialize Awesome Notifications with multiple channel configurations
  Future<void> _initializeAwesomeNotifications() async {
    await _awesomeNotifications.initialize(
      null, // Use default icon
      [
        NotificationChannel(
          channelKey: _channelKey,
          channelName: 'Basic Notifications',
          channelDescription: 'Basic notifications for users',
          defaultColor: const Color(0xFF9D50DD),
          importance: NotificationImportance.Max,
          ledColor: Colors.white,
          channelShowBadge: false,
          locked: true,
          defaultRingtoneType: DefaultRingtoneType.Ringtone,
          onlyAlertOnce: true,
        ),
        NotificationChannel(
          channelKey: _bigPictureChannelKey,
          channelName: 'Big Picture Notifications',
          channelDescription: 'Notifications with large images',
          defaultColor: const Color(0xFF9D50DD),
          importance: NotificationImportance.High,
          ledColor: Colors.white,
          channelShowBadge: true,
          defaultRingtoneType: DefaultRingtoneType.Notification,
        ),
        NotificationChannel(
          channelKey: _progressChannelKey,
          channelName: 'Progress Notifications',
          channelDescription: 'Notifications showing progress',
          defaultColor: const Color(0xFF9D50DD),
          importance: NotificationImportance.Low,
          ledColor: Colors.white,
          channelShowBadge: false,
          onlyAlertOnce: true,
        ),
        NotificationChannel(
          channelKey: _actionChannelKey,
          channelName: 'Action Button Notifications',
          channelDescription: 'Notifications with interactive buttons',
          defaultColor: const Color(0xFF9D50DD),
          importance: NotificationImportance.High,
          ledColor: Colors.white,
          channelShowBadge: true,
          defaultRingtoneType: DefaultRingtoneType.Notification,
        ),
      ],
      debug: true,
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: _channelGroupKey,
          channelGroupName: 'Notification Categories',
        ),
      ],
    );
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    try {
      final result = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('User granted permission: ${result.authorizationStatus}');
    } catch (e) {
      debugPrint('Error requesting permission: $e');
    }
  }

  /// Get FCM or APNS token based on platform
  Future<String> getToken() async {
    String? token;
    if (Platform.isIOS) {
      token = await FirebaseMessaging.instance.getAPNSToken();
      await sl<UpdateDeviceTokenRepo>().updateDeviceToken(
        deviceToken: token ?? "",
      );
    } else {
      token = await FirebaseMessaging.instance.getToken();
      await sl<UpdateDeviceTokenRepo>().updateDeviceToken(
        deviceToken: token ?? "",
      );
    }
    if (token == null) {
      debugPrint('Failed to get FCM/APNS token');
      return '';
    }
    debugPrint('FCM/APNS token: $token');
    return token;
  }

  /// Subscribe to a specific topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Listen for FCM token refresh
  void _listenForTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh
        .listen((fcmToken) {
          debugPrint('FCM token refreshed: $fcmToken');
          sl<UpdateDeviceTokenRepo>().updateDeviceToken(deviceToken: fcmToken);
        })
        .onError((error) {
          debugPrint('Error refreshing FCM token: $error');
        });
  }

  /// Handle foreground messages
  void _onForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received: ${message.data}');
    final notificationData = message.notification;
    if (notificationData != null) {
      showInstantNotification(
        title: notificationData.title ?? 'Notification',
        body: notificationData.body ?? '',
        payload: message.data,
      );
    }
  }

  /// Handle messages opened from background
  Future<void> _onMessageOpenedApp(RemoteMessage message) async {
    // Dismiss to prevent re-tap duplications
    await _awesomeNotifications.dismissAllNotifications();
    await _setPendingCallFromMessage(message);
    // Try navigate immediately if app is in foreground and navigator is ready
    final call = await consumePendingCall();
    if (call != null) {
      try{
        NavigationService.scaffoldMessengerKey.currentState?.showMaterialBanner(MaterialBanner(content: Text("Trying to join inside a call"), actions: []));

        final result = await sl<CallRemoteDataSource>().joinCall(
          callId: call.id!,
        );
        result.fold(
              (l) {
            ScaffoldMessenger.of(
              NavigationService.context!,
            ).showSnackBar(SnackBar(content: Text(l.message)));
            return null;
          },
              (r) async {
            final MyCallModel updated = MyCallModel(
                doctorId: call.doctorId,
                patientId: call.patientId,
                endedAt: call.endedAt,
                startedAt: call.startedAt,
                id: call.id,
                agoraToken: r,
                channelName: call.channelName,
                durationInMinutes: call.durationInMinutes
            );
            log(
              "PATIENT CALL DATA ${updated.toJson()}",
            );
            NavigationService.scaffoldMessengerKey.currentState?.hideCurrentMaterialBanner();
            NavigationService.navigateToVideoOnce(updated);
          },
        );
      }catch(e){
        log(e.toString());
      }
    }
  }

  /// Handle background messages
  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    // In background isolate: persist only; do not navigate here
    await _setPendingCallFromMessage(message);
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) => _firebaseMessagingBackgroundHandler(message);

  /// Navigate to video call screen
  static Future<void> _setPendingCallFromMessage(RemoteMessage message) async {
    try {
      log(message.data.toString());
      if (message.data["route"] == null) return;
      final map = toDynamicMap(message.data);
      await SharedPreferencesService.write(_pendingCallKey, jsonEncode(map));
    } catch (e) {
      debugPrint('Error setting pending call: $e');
    }
  }

  static Future<MyCallModel?> consumePendingCall() async {
    try {
      final raw = await SharedPreferencesService.read(_pendingCallKey);
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      await SharedPreferencesService.write(_pendingCallKey, '');
      return MyCallModel.fromJson(map);
    } catch (e) {
      debugPrint('Error consuming pending call: $e');
      return null;
    }
  }

  /// Show instant notification
  Future<void> showInstantNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
    int? id,
  }) async {
    try {
      final notificationId =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _awesomeNotifications.createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: _channelKey,
          title: title,
          body: body,
          payload: payload != null ? toStringMap(payload) : null,
          notificationLayout:
              payload != null
                  ? NotificationLayout.Default
                  : NotificationLayout.Inbox,
        ),
      );
      debugPrint('Instant notification shown: $title');
    } catch (e) {
      debugPrint('Error showing instant notification: $e');
    }
  }

  /// Schedule a notification
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
    Map<String, dynamic>? payload,
    int? id,
  }) async {
    try {
      final notificationId =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _awesomeNotifications.createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: _channelKey,
          title: title,
          body: body,
          payload: payload != null ? toStringMap(payload) : null,
          notificationLayout:
              payload != null
                  ? NotificationLayout.Default
                  : NotificationLayout.Inbox,
        ),
        schedule: NotificationCalendar.fromDate(
          date: scheduledTime,
          allowWhileIdle: true,
          preciseAlarm: true,
        ),
      );
      debugPrint('Notification scheduled for: $scheduledTime');
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Show notification with big picture
  Future<void> showBigPictureNotification({
    required String title,
    required String body,
    required String bigPictureUrl,
    Map<String, dynamic>? payload,
    int? id,
  }) async {
    try {
      final notificationId =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _awesomeNotifications.createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: _bigPictureChannelKey,
          title: title,
          body: body,
          bigPicture: bigPictureUrl,
          notificationLayout: NotificationLayout.BigPicture,
          payload: payload != null ? toStringMap(payload) : null,
        ),
      );
      debugPrint('Big picture notification shown: $title');
    } catch (e) {
      debugPrint('Error showing big picture notification: $e');
    }
  }

  /// Show progress bar notification
  Future<void> showProgressNotification({
    required String title,
    required String body,
    required double progress,
    double maxProgress = 100,
    String? payload,
    int? id,
  }) async {
    try {
      final notificationId =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _awesomeNotifications.createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: _progressChannelKey,
          title: title,
          body: body,
          payload: payload != null ? {'data': payload} : null,
          notificationLayout: NotificationLayout.ProgressBar,
          progress: progress.clamp(
            0,
            100,
          ), // Ensure progress is between 0 and 100
        ),
      );
      debugPrint(
        'Progress notification shown: $title, Progress: $progress/$maxProgress',
      );
    } catch (e) {
      debugPrint('Error showing progress notification: $e');
    }
  }

  /// Dismiss a notification by its ID (useful for progress notifications after completion)
  Future<void> dismissNotificationById(int id) async {
    try {
      await _awesomeNotifications.dismiss(id);
      debugPrint('Notification dismissed: $id');
    } catch (e) {
      debugPrint('Error dismissing notification: $e');
    }
  }

  /// Show notification with action buttons
  Future<void> showActionButtonNotification({
    required String title,
    required String body,
    required List<NotificationActionButton> actionButtons,
    String? payload,
    int? id,
  }) async {
    try {
      final notificationId =
          id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);
      await _awesomeNotifications.createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: _actionChannelKey,
          title: title,
          body: body,
          payload: payload != null ? {'data': payload} : null,
          notificationLayout: NotificationLayout.Default,
        ),
        actionButtons: actionButtons,
      );
      debugPrint('Action button notification shown: $title');
    } catch (e) {
      debugPrint('Error showing action button notification: $e');
    }
  }

  /// Convert Map<String, dynamic> to Map<String, String?>?
  static Map<String, String?>? toStringMap(Map<String, dynamic>? input) {
    if (input == null) {
      debugPrint('Input map is null, returning null');
      return null;
    }
    try {
      final result = <String, String?>{};
      input.forEach((key, value) {
        result[key] = value?.toString();
      });
      debugPrint('Converted to String map: $result');
      return result;
    } catch (e) {
      debugPrint('Error converting to String map: $e');
      return null;
    }
  }

  /// Convert Map<String, String?>? to Map<String, dynamic>
  static Map<String, dynamic> toDynamicMap(Map<String, dynamic>? input) {
    if (input == null) {
      debugPrint('Input map is null, returning empty dynamic map');
      return {};
    }
    try {
      final result = <String, String>{};
      input.forEach((key, value) {
        result[key] = value!;
      });
      debugPrint('Converted to dynamic map: $result');
      return result;
    } catch (e) {
      debugPrint('Error converting to dynamic map: $e');
      return {};
    }
  }

  /// Start listening for notification events
  Future<void> _startListeningNotificationEvents() async {
    debugPrint('Starting notification event listeners');
    _awesomeNotifications.setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
    );
  }

  /// Handle notification actions
  static Future<void> _onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    debugPrint(
      'Notification action received: ${receivedAction.buttonKeyPressed}',
    );
    log("afakfj ${receivedAction.payload.toString()}");

    if (receivedAction.payload != null) {
      try {
        if (receivedAction.id != null) {
          await _awesomeNotifications.dismiss(receivedAction.id!);
        }
        Map<String, dynamic> jsonMap = toDynamicMap(receivedAction.payload!);
        final call = MyCallModel.fromJson(jsonMap);
        log("call ${call.toJson()}", name: "call from notification");

        final result = await sl<CallRemoteDataSource>().joinCall(
          callId: call.id!,
        );
        result.fold(
          (l) {
            ScaffoldMessenger.of(
              NavigationService.context!,
            ).showSnackBar(SnackBar(content: Text(l.message)));
            return null;
          },
          (r) async {
            final MyCallModel updated = MyCallModel(
              doctorId: call.doctorId,
              patientId: call.patientId,
              endedAt: call.endedAt,
              startedAt: call.startedAt,
              id: call.id,
              agoraToken: r,
              channelName: call.channelName,
              durationInMinutes: call.durationInMinutes
            );
            log(
              "PATIENT CALL DATA ${updated.toJson()}",
            );
            NavigationService.navigateToVideoOnce(updated);
          },
        );
      } catch (e) {
        debugPrint('Error handling notification action: $e');
      }
    }
  }

  /// Get Firebase access token for sending push notifications
  static Future<String> _getAccessToken() async {
    const serviceAccountJson = {
      "type": "service_account",
      "project_id": "estasherny-43801",
      "private_key_id": "c8de20fa4f110ba97b26b6729c35cbe81e873c6c",
      "private_key":
          "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDfinn7PAgeU9Cz\nO1dRi9gLYfFLuQRTZoYfO377qoJp4SPGru1CfiXbaZPj3DOhYMtKiSz3S62MQtXu\nXuIhG8EWF/fMwI/3vWmlW8BarMnd1XVfHXvS5GzBz/jG2BBz9SY6BCwHvpxorch3\nNeOBycXtx5Idj8DNQq+3t2nY0JnP1r//+58/XCiu1BPOva8ixmtXEsFvLrcnR3RM\nMcqJEAzLJv+5cpf8gizm0h7hyx54CUTC9auTk0qdioUymK4NRhImrbt2BzBtFJ1J\nj/zmu8Nmf0APbCUihcq1qMoAGRIA0U/WPXpPTLRuuq8sKEGsGIE75Fal34ASopRX\n3CgWTeYzAgMBAAECggEACrxgUmAWNbqpxcneTjTMqfNIvu3CVu0QGPTnCtgsDkC5\nUqP5Eh3z3H9MEn/zXNdEvC4tYi0Yxyk4lAuriZKHKfP5uzQuVeQbbE0lRlWRFl3X\nlrtYRI8i6AYAeTBMTf1imhu0L6UIZwCdpZgJdqTFpD9W9aN/S3xd6xFcfIS8Nl6P\ne2tTheDwbtoDgxxRBvYjJqJyaDxjTN/VjANLiSOr2ARPqmtn3ZgN1GGWcDg91LN7\nC7Hjg986PpMXZvoVHd0tqKQGAlqTLOmgZmoL9Ku79gqcxv29fKmCQA45TR1wlxbI\nq4ULFUJfPtGeLEKbVP+b3c9P1ICy5I0mQ/Ik/mdizQKBgQD0MyVB930JjM9L3OKG\naVsO1hqXfO5RHy7OwJ7dsjmwbJ5OTdtzmGe81mrSpbcF4JLc4ya0XjwRgM44hnfg\njt6cBHROcbdoN3USlei13BRVUqk0yVa+B2Bfn87l0i3eFFqZb0xRlXex+rzI7qbW\nS0DKfsibNNj09gyqMk4qJX233wKBgQDqV8WnpPY8Y72/HB+M0wa91sTrd3QK/0Kz\n9C7Mbss4KQDZij9mWm5XI+40n2nwvhIuhOwwM9thy6iT6m54LafgXwHH6wKDE4UA\nWUEsOWflqEPxCPWaUGE/M0FxEEseu9YD7gVnKoZHCwp3WcmDz4smAsG5bFizG5ss\n9IRwqK3sLQKBgHbHLdchTwNHJ0lKHjCsrCrSP0rx7GUu2rCcBmnlF6RVoMaLnjNi\nrQqv7HObQSOtsSGZpyjSMTt+QFBEL6jdNTAEBqJlM4WQe/RXUEKs0oMR2tWfHP7/\nTYQVkig9DCxaEBtThHamUfsS76J4WlQfdFtKQb8kfGbiCxT5tQVRCQ5XAoGBALfi\nvAS620Wz9pbaGJ/Gj8mzl741c+eVOeA/weFFJ04gTrxlUS6d02uplCfS16zDWT0L\nrNJ+Pq3Uw6meEaVYHh1gL+OSM9xrGriVUSDEwxRhHz8qip7WaBjRvY5c/LVXK67V\nvYOgyNFChqn02L4Hw+bFzwITVN7m0LNMBAjrM97ZAoGAI1KvUKAIfHfWKdJ5TvpJ\n3wi14R62p5TgCCcDW908FZ+CcFwi7Af8oe2uGeUHDszOEJVEmFOKQ6tS0AuwhpLw\nujsJY5aAnavtHYqXgOPmD7pxjUetSDIiyIflDv0sI6wFrF3rc/70hrzxlk4bc+ww\nUVPBNyFTpM7ZqPBBM4o6uFU=\n-----END PRIVATE KEY-----\n",
      "client_email":
          "firebase-adminsdk-fbsvc@estasherny-43801.iam.gserviceaccount.com",
      "client_id": "109079682596151540713",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url":
          "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url":
          "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40estasherny-43801.iam.gserviceaccount.com",
      "universe_domain": "googleapis.com",
    };

    const scopes = [
      "https://www.googleapis.com/auth/userinfo.email",
      "https://www.googleapis.com/auth/firebase.database",
      "https://www.googleapis.com/auth/firebase.messaging",
    ];

    try {
      final client = await auth.clientViaServiceAccount(
        auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
        scopes,
      );
      final credentials = await auth.obtainAccessCredentialsViaServiceAccount(
        auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
        scopes,
        client,
      );
      client.close();
      return credentials.accessToken.data;
    } catch (e) {
      debugPrint('Error obtaining access token: $e');
      return '';
    }
  }

  /// Send push notification
  Future<void> sendPushNotification({
    required String deviceToken,
    required String title,
    required String body,
    required MyCallModel data,
  }) async {
    try {
      final accessToken = await _getAccessToken();
      if (accessToken.isEmpty) {
        debugPrint('Failed to obtain access token');
        return;
      }
      final endpointFCM =
          'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send';

      // FCM v1 requires all data values to be strings
      final Map<String, dynamic> original = data.toJson();
      final Map<String, String?> stringPayload =
          toStringMap({'route': 'call', ...original})!;
      log("stringPayload $stringPayload");
      final message = {
        "message": {
          "token": deviceToken,
          "notification": {"title": title, "body": body},
          "data": stringPayload,
        },
      };

      final response = await sl<Dio>().post(
        endpointFCM,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
        ),
        data: jsonEncode(message),
      );

      if (response.statusCode == 200) {
        debugPrint('Push notification sent successfully');
      } else {
        debugPrint('Failed to send push notification: ${response.data}');
      }
    } on DioException catch (e) {
      debugPrint('Error sending push notification: $e');
    }
  }
}
