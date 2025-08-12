import 'package:echobridge/controllers/notification/notification_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'config/firebase_setup.dart';
import 'controllers/authentication/authentication_controller.dart';
import 'controllers/event/event_controller.dart';
import 'core/services/notification_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // await DatabaseInitializer.initializeUserData();
  // await DatabaseInitializer.initializeEventData();

  tz.initializeTimeZones();
  await NotificationService.init();

  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.getString('email');

  Get.put(EventController());
  Get.put(AuthenticationController());
  Get.put(NotificationController());
  await GetStorage.init();


  runApp(const App());
}