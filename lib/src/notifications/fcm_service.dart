import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class FcmService {
  static const String _fcmUrl =
      'https://fcm.googleapis.com/v1/projects/hexco-a8518/messages:send';
  static const String _scope =
      'https://www.googleapis.com/auth/firebase.messaging';

  // Load the service account json from assets
  Future<String?> _getAccessToken() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/service_account.json');
      final accountCredentials = ServiceAccountCredentials.fromJson(jsonString);

      final scopes = [_scope];
      final authClient =
          await clientViaServiceAccount(accountCredentials, scopes);
      final accessToken = authClient.credentials.accessToken.data;
      authClient.close();
      return accessToken;
    } catch (e) {
      print('Error getting access token: $e');
      return null;
    }
  }

  Future<bool> sendNotification({
    required String token,
    required String title,
    required String body,
    required Map<String, String> data,
  }) async {
    try {
      final String? accessToken = await _getAccessToken();
      if (accessToken == null) {
        print('Could not generate access token');
        return false;
      }

      final Map<String, dynamic> message = {
        'message': {
          'token': token,
          'notification': {
            'title': title,
            'body': body,
          },
          'data': data,
          'android': {
            'priority': 'high',
            'notification': {
              'sound': 'default',
            },
          },
          // iOS configuration (optional for now)
          'apns': {
            'payload': {
              'aps': {
                'sound': 'default',
              },
            },
          },
        }
      };

      final response = await http.post(
        Uri.parse(_fcmUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(message),
      );

      if (response.statusCode == 200) {
        print('Notification sent successfully');
        return true;
      } else {
        print('Failed to send notification: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error sending notification: $e');
      return false;
    }
  }
}
