
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:qmi_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/constant.dart';
import 'LoginScreen.dart';
import 'BottomNavScreen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class SelectLanguageScreen extends StatefulWidget {
  const SelectLanguageScreen({Key? key}) : super(key: key);

  @override
  _SelectLanguageScreen createState() => _SelectLanguageScreen();
}

class _SelectLanguageScreen extends State<SelectLanguageScreen> {

  @override
  void initState() {


    super.initState();
  }


  @override
  Widget build(BuildContext context) {

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    return Scaffold(
      body: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Container(
                color: Colors.white,
              ),

              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Lottie.asset(
                          'assets/images/language_anim.json',
                          width: 350,
                          height: 250,
                          fit: BoxFit.fill,
                        )

                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding:  EdgeInsets.only(top: 20.0),
                          child: Container(
                            width: 350,
                            child: Text(
                              "Choose Your Language",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 22,
                                  color: Colors.black,
                                  fontFamily: 'Lato',
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 30,left: 30,right: 30),
                      child: Container(
                        // Your Button
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          child: Text(
                            "English"??'',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontFamily: 'OpenSans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            // primary: Colors.purple,
                              primary: kBlackColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25))),
                          onPressed: () async {
                            var locale = Locale('en', 'US');
                            Get.updateLocale(locale);
                            Navigator.push(context,MaterialPageRoute(builder: (context) => LoginScreen()));
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 30,left: 30,right: 30),
                      child: Container(
                        // Your Button
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          child: Text(
                            "Hindi"??'',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontFamily: 'OpenSans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            // primary: Colors.purple,
                              primary: kBlackColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25))),
                          onPressed: () async {

                            var locale = Locale('hi', '');
                            Get.updateLocale(locale);
                            Navigator.push(context,MaterialPageRoute(builder: (context) => LoginScreen()));
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
      ),
    );
  }
}
