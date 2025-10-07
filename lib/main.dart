
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:qmi_app/screens/LoginScreen.dart';
import 'package:qmi_app/screens/SplashScreen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
Future main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // runApp(const MyApp());
  runApp( GetMaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
     locale: Locale('hi'),
      supportedLocales: [
        Locale('en'),
        Locale('hi'),
      ],
      home: SplashScreen())

    /* home: BottomNavScreen())*/
  );
}