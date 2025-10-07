
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:qmi_app/screens/SelectLanguageScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/constant.dart';
import 'LoginScreen.dart';
import 'BottomNavScreen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {


    super.initState();
    init();
  }


  Future<void> init() async {
    await Future.delayed(const Duration(seconds: 3));
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String loginDate = prefs.getString('loginTime') ?? '';
    print("loginTime"+" "+loginDate);

    var now = DateTime.now();
    var formatter = DateFormat('yyyy-MM-dd h:mm a');
    String currentTime = formatter.format(now);
    print("currentTime"+" "+currentTime);


    if(loginDate.isEmpty){

      Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder: (context) => SelectLanguageScreen()),ModalRoute.withName("/HOME"));
    }
    else{
      DateTime time1 = formatter.parse(loginDate);
      DateTime time2 = formatter.parse(currentTime);

      Duration difference = time2.difference(time1);

      int hoursDifference = difference.inHours;
      int minutesDifference = difference.inMinutes % 60;
      print('Difference: $hoursDifference hours and $minutesDifference minutes');

      if(hoursDifference>=12){

        Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder: (context) => SelectLanguageScreen()),ModalRoute.withName("/HOME"));
      }
      else {

        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => BottomNavScreen()),
            ModalRoute.withName("/HOME"));
      }
    }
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

                        /*Lottie.asset(
                          'assets/images/splash_animation.json',
                          width: 300,
                          height: 300,
                          fit: BoxFit.fill,
                        )*/

                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 30),
                            child: Container(
                              width: 230,
                              height: 230,
                              decoration: const BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage("assets/images/logo.png"),
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                          ),
                        ),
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
                              "QMIPL App",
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

                   /* Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding:  EdgeInsets.only(top: 30.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              backgroundColor: Colors.white70,
                              valueColor: AlwaysStoppedAnimation(appColor),
                              strokeWidth: 3,
                            ),
                          )
                        ),
                      ],
                    ),*/
                  ],
                ),
              ),
            ],
          )
      ),
    );
  }
}
