import 'package:cloud_firebase/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class FcmUtils {
  static Future<void> initialize() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      criticalAlert: true,
      sound: true,
    );

    //Foreground/Running/visible
    FirebaseMessaging.onMessage.listen(_handleForegroundNotification);
    //Background/minimize/hide
    //Notify as notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundNotification);
    //Killed/Dead
    FirebaseMessaging.onBackgroundMessage(handleBackgroundNotification);
  }
  static void _handleBackgroundNotification(RemoteMessage message){
    print(message.notification?.title);
    print(message.notification?.body);
    print(message.data);
  }
  static void _handleForegroundNotification(RemoteMessage message){
    print(message.notification?.title);
    print(message.notification?.body);
    print(message.data);

    final context=MyApp.navigatorKey.currentContext!;

    showDialog(context: context, builder: (ctx){
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message.notification?.title ?? '',style: TextTheme.of(context).titleSmall,),
              Text(message.notification?.body ?? ''),
            ],
          ),
        ),
      );
    }
    );
  }
  static Future<String?> getFCMToken()async{
    //TODO: send to the backend while you are loggin in
   String? fcmToken= await FirebaseMessaging.instance.getToken();
    return fcmToken;
  }

  static Future<String?> onRefreshToken()async{
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken){
      //TODO: send to backend api(Refresh token)
    });
  }


}
Future<void> handleBackgroundNotification(RemoteMessage message)async{}