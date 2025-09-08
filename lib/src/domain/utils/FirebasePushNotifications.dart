import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:indriver_clone_flutter/firebase_options.dart';
import 'package:indriver_clone_flutter/main.dart';
import 'package:indriver_clone_flutter/src/presentation/pages/driver/clientRequests/DriverClientRequestsPage.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:vibration/vibration.dart';

late AndroidNotificationChannel channel;
bool isFlutterLocalNotificationsInitialized = false;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
final player = AudioPlayer();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configura notificaciones locales si no está hecho
  await setupFlutterNotifications();

  // Mostrar notificación FCM si viene
  showFlutterNotification(message);

  print('Handling a background message ${message.messageId}');
  print('INFORMACION NOTIFICACION BACKGROUND: ${message.data}');

  // 🔔 Vibración de emergencia estilo "alarma de peligro"
  if (await Vibration.hasVibrator() ?? false) {
    // Patrón: 3 pulsos rápidos, pausa corta, repetir 5 veces
    await Vibration.vibrate(
      pattern: [
        0, 150, 100, 150, 100, 150, 300, // Repetición 1
        150, 100, 150, 100, 150, 300, // Repetición 2
        150, 100, 150, 100, 150, 300, // Repetición 3
        150, 100, 150, 100, 150, 300, // Repetición 4
        150, 100, 150, 100, 150, // Repetición 5
      ],
      intensities: [
        255,
        255,
        255,
        255,
        255,
        0,
        255,
        255,
        255,
        255,
        255,
        0,
        255,
        255,
        255,
        255,
        255,
        0,
        255,
        255,
        255,
        255,
        255,
        0,
        255,
        255,
        255,
        255,
        255,
      ],
    );
  }

  // 🎵 Reproducir sonido de alerta
  await player.play(AssetSource('sounds/alert2.mp3'));
  Future.delayed(const Duration(milliseconds: 4500), () {
    player.stop();
  });

  // ⚠️ Notificación local "manual" aunque no haya datos FCM
  flutterLocalNotificationsPlugin.show(
    DateTime.now().millisecond, // id único
    "¡Alerta crítica!",
    "Se ha detectado un evento urgente",
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: 'launch_background',
      ),
    ),
  );
}

Future<void> setupFlutterNotifications() async {
  if (isFlutterLocalNotificationsInitialized) {
    return;
  }

  // 🔧 IMPORTANTE: Usar el mismo channelId que en el backend
  channel = const AndroidNotificationChannel(
    'default_channel', // ✅ Mismo que en backend
    'Default Notifications', // título
    description: 'Canal para notificaciones importantes', // descripción
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  isFlutterLocalNotificationsInitialized = true;
}

void showFlutterNotification(RemoteMessage message) {
  print('---------- NOTIFICACION PRIMER PLANO -----------');
  print('DATA FOREGROUND : ${message.data}');
  print('NOTIFICATION FOREGROUND: ${message.notification?.title}');
  print('NOTIFICATION FOREGROUND: ${message.notification?.body}');

  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;

  if (notification != null && android != null && !kIsWeb) {
    flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: 'launch_background',
        ),
      ),
    );
  }
}

// 🔧 NUEVO: Función para obtener y guardar el token FCM
Future<void> initializeFCMToken() async {
  try {
    // Obtener el token actual
    String? token = await FirebaseMessaging.instance.getToken();
    print("🔔 FCM TOKEN OBTENIDO: $token");

    if (token != null) {
      // Aquí debes guardar el token en tu backend
      await saveTokenToDatabase(token);
    }

    // Escuchar cambios en el token
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print("🔄 TOKEN ACTUALIZADO: $newToken");
      // Actualizar en la base de datos
      saveTokenToDatabase(newToken);
    });
  } catch (e) {
    print("❌ Error obteniendo FCM token: ${e.toString()}");
  }
}

// 🔧 NUEVO: Función para guardar token en tu backend
Future<void> saveTokenToDatabase(String token) async {
  try {
    // Aquí debes hacer una llamada HTTP a tu backend para guardar el token
    // Ejemplo:
    /*
    final response = await http.post(
      Uri.parse('http://tu-backend.com/api/users/update-token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': getCurrentUserId(), // función que obtenga el ID del usuario actual
        'notification_token': token,
      }),
    );
    
    if (response.statusCode == 200) {
      print("✅ Token guardado correctamente en BD");
    } else {
      print("❌ Error guardando token: ${response.body}");
    }
    */

    // Por ahora solo lo imprimimos
    print("💾 GUARDANDO TOKEN EN BD: $token");
  } catch (e) {
    print("❌ Error guardando token en BD: $e");
  }
}

void onMessageListener() async {
  // 🔧 NUEVO: Inicializar FCM token
  await initializeFCMToken();

  // Cuando la app se abre desde un estado TERMINADO (cerrada por completo)
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      print('---------- NOTIFICACION ENTRANTE APP TERMINADA ---------');
      print('INFORMACION NOTIFICACION: ${message.data}');
      _handleNotificationAction(message);
    }
  });

  // NOTIFICACIONES EN PRIMER PLANO
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('---------- NOTIFICACION EN PRIMER PLANO ---------');
    print('INFORMACION: ${message.data}');
    showFlutterNotification(message);
  });

  // Cuando el usuario toca la notificación y abre la app
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('---------- NOTIFICACION CLICKEADA -----------');
    print('INFORMACION NOTIFICACION CLICKEADA: ${message.data}');
    _handleNotificationAction(message);
  });
}

// 👇 Función para manejar la acción de la notificación
void _handleNotificationAction(RemoteMessage message) {
  if (message.data['type'] == 'CLIENT_REQUEST') {
    if (navigatorKey.currentContext != null) {
      Navigator.pushNamed(
        navigatorKey.currentContext!,
        'driver/client/request',
      );
    }
  }
}
