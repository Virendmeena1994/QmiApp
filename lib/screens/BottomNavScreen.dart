import 'package:dio/dio.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Helpers/constant.dart';
import 'AccountScreen.dart';
import 'HomeScreen.dart';
import 'SettingsScreen.dart';
import 'SplashScreen.dart';
import 'BottomNavScreen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DrawerItem {
  String title;
  IconData icon;
  DrawerItem(this.title, this.icon);
}

class BottomNavScreen extends StatefulWidget {

 /* final drawerItems = [
    new DrawerItem("Dashboard", Icons.dashboard),
    new DrawerItem("Home", Icons.home_filled),
    new DrawerItem("Account", Icons.account_balance_wallet_rounded),
    new DrawerItem("Settings", Icons.settings),

  ];*/



  @override
  _BottomNavScreen createState() => _BottomNavScreen();
}

class _BottomNavScreen extends State<BottomNavScreen> {
  GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  BuildContext? newcontext;

  PageController? pageController;
  int rxIndex = 0;
  final List<String> appBarTitle = ["Home", "My Account", "Add Story","Levels","Leaderboard"];
  var Title = 'Home';
  var drawerItems = [];

  void checkLang(){
    final locale = Get.locale;

    if(locale.toString()=='hi'){
      print("Hindi"+" "+locale.toString());
       drawerItems = [

        DrawerItem("होम", Icons.home_filled),
        DrawerItem("लोग आउट", Icons.account_balance_wallet_rounded),
        DrawerItem("भाषा बदलें", Icons.account_balance_wallet_rounded),

      ];
    }
    else{
      print("English"+" "+locale.toString());
       drawerItems = [

        DrawerItem("Home", Icons.home_filled),
        DrawerItem("Logout", Icons.account_balance_wallet_rounded),
        DrawerItem("Change Language", Icons.account_balance_wallet_rounded),


      ];
    }

  }

  int _selectedDrawerIndex = 0;
  _getDrawerItemWidget(int pos) {
    switch (pos) {
      case 0:
        return new HomeScreen();

      case 1:
        return new AlertDialog(
          title: Text(AppLocalizations.of(context)?.logout??""),
          content: Text(AppLocalizations.of(context)?.are_you_sure??""),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomNavScreen()),
                    ModalRoute.withName("/HOME"));
              },
              child: Text(AppLocalizations.of(context)?.cancel??""),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _performLogout(); // Perform the logout operation
              },
              child: Text(AppLocalizations.of(context)?.logout??""),
            ),
          ],
        );

      case 2:
        return new AlertDialog(
          title: Text(AppLocalizations.of(context)?.change_lang??""),
          content: Text(AppLocalizations.of(context)?.are_sure_lan??""),
          actions: [
            TextButton(
              onPressed: () {
                var locale = Locale('en', 'US');
                Get.updateLocale(locale);
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomNavScreen()),
                    ModalRoute.withName("/HOME"));
              },
              child: Text(AppLocalizations.of(context)?.english??""),
            ),
            TextButton(
              onPressed: () {
                var locale = Locale('hi', '');
                Get.updateLocale(locale);
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomNavScreen()),
                    ModalRoute.withName("/HOME"));
              },
              child: Text(AppLocalizations.of(context)?.hindi??""),


            ),
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomNavScreen()),
                    ModalRoute.withName("/HOME"));
              },
              child: Text(AppLocalizations.of(context)?.cancel??""),
            ),

          ],
        );


      default:
        return new Text("Screen Not Found");
    }
  }
Future<void> _performLogout() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setString('loginTime', '');
  Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => SplashScreen()),
      ModalRoute.withName("/HOME"));
}



  _onSelectItem(int index) {
    setState(() => _selectedDrawerIndex = index);
    Navigator.of(context).pop(); // close the drawer
  }
  @override
  void initState() {
    pageController = PageController(initialPage: 0, keepPage: true);
    checkLang();
    super.initState();
  }
  void bottomChange(index) {
    setState(() {
      print(index);
      pageController!.jumpToPage(index);
      rxIndex = index;
      Title=appBarTitle[index];
    });
  }

  getStringValuesSF() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    //Return String
    String strToken= prefs.getString('userToken')??'';
    String strUserID= prefs.getString('strUserID')??'';
    print(strToken);
    print(strUserID);

  }

  @override
  Widget build(BuildContext context) {
    newcontext=context;
    var drawerOptions = <Widget>[];
    for (var i = 0; i < drawerItems.length; i++) {
      var d = drawerItems[i];
      drawerOptions.add(
          new ListTile(
            leading: new Icon(d.icon),
            title: new Text(d.title),
            selected: i == _selectedDrawerIndex,
            onTap: () => _onSelectItem(i),
          ),

      );
    }



    return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            title:  Text(drawerItems[_selectedDrawerIndex].title,style: TextStyle(
                color: Colors.white
            )),
            iconTheme: IconThemeData(color: Colors.white),
            backgroundColor: kBlackColor,
            elevation: 1,
          ),
          drawer:  Drawer(
            child:  Column(
              children: <Widget>[
                Container(
                  height: 300.0,
                  child:  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Colors.white,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            SizedBox(
                              height: 40,
                            ),



                            Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding:  EdgeInsets.only(top: 30),
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration:  BoxDecoration(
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
                      ],
                    ),
                  ),
                ),
                new Column(children: drawerOptions,)
              ],
            ),
          ),
          body: _getDrawerItemWidget(_selectedDrawerIndex),

        ));
  }
}
