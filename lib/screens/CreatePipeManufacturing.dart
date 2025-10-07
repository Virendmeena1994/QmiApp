import 'dart:convert';

import 'package:date_format/date_format.dart';
import 'package:dio/dio.dart';
import 'package:dropdown_search/dropdown_search.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:qmi_app/models/ProjectModel.dart';
import 'package:qmi_app/screens/AddRawMaterailCoil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/APIService.dart';
import '../../helpers/constant.dart';
import '../../services/BaseURL.dart';
import '../models/ItemGroupModel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';



class CreatePipeManufacturing extends StatefulWidget {


  const CreatePipeManufacturing({Key? key}) : super(key: key);

  @override
  _CreatePineManufacturing createState() => _CreatePineManufacturing();
}

class _CreatePineManufacturing extends State<CreatePipeManufacturing> {

  bool checkTerms = false;
  bool _isLoading = true;

  String strLoginId = "";
  String strLoginUserType = "";
  DateTime selectedDate = DateTime.now();
  DateTime selectedEndDate = DateTime.now();
  var transactionDate;
  String fromDate = 'Select Date';
  String endDate = 'End Date';
  String strToken='';
  String strUserID='';
  List<DataRow> _rowList = [];
  List<Map<String, dynamic>> itemData = [];
  late var itemName = TextEditingController();
  late var newPipeNumber = TextEditingController();
  late var lastPipeNumber = TextEditingController();
  late var pipeLength = TextEditingController();

  late var uNumber = TextEditingController();
  late var pipeBody = TextEditingController();
  late var pipeTe = TextEditingController();
  late var pipePD = TextEditingController();
  late var pipeOD = TextEditingController();
  late var pipeRA = TextEditingController();

  String initialValue = 'Select Pipe Size';
  String userTypeId = '99';
  var itemListName = [
    'Select Pipe Size',

  ];

  var itemListId = [
    '99',

  ];

  String initialProject = 'Select Project';
  String projetId = '99';
  var projectListName = [
    'Select Project',

  ];

  var projectListId = [
    '99',

  ];




  ItemGroupModel? itemGroupModel;
  ProjectModel? projectModel;

  void _addRow() {
    // Built in Flutter Method.
    setState(() {
      itemData.add({
        "coil_no": "",
        "heat_no": "",
        "avl_qty": "",
        "qty_used": "",
      });

      _rowList.clear();
      setState(() {
        int rowPosition=0;
        for ( int i = 0; i < itemData.length; i++) {
          rowPosition=i;
          _rowList.add(DataRow(cells: <DataCell>[
           // DataCell(Center(child: Text(i.toString()))), //s sno
            DataCell(Center(child: Text(itemData[i]['coil_no']))),
            DataCell(Center(child: Text(itemData[i]['qty_used']))),
            DataCell(showEditIcon: true, onTap: () async {

              SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.setBool('editAddOn', false);
              prefs.setBool('createAddOn', true);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddRawMaterailCoil(itemData: itemData, index: i),
                ),
              ).then((value) {
                setState(() {
                  updateList(i);
                });
              });
            }, Center(child: Text('Edit'))),


          ]));

        }
        openPopup(rowPosition);

        print(_rowList.length);

      });


    });
  }

   openPopup(int index) async {
     SharedPreferences prefs = await SharedPreferences.getInstance();
     prefs.setBool('editAddOn', false);
     prefs.setBool('createAddOn', true);
     Navigator.push(
       context,
       MaterialPageRoute(
         builder: (context) =>
             AddRawMaterailCoil(itemData: itemData, index: index),
       ),
     ).then((value) {
       setState(() {
         updateList(index);
       });
     });
   }
  updateList(int position) {
    print(itemData);

    setState(() {
      _rowList.clear();
      for (int i = 0; i < itemData.length; i++) {
        _rowList.add(DataRow(cells: <DataCell>[
        //  DataCell(Center(child: Text(i.toString()))), //s sno
          DataCell(Center(child: Text(itemData[i]['coil_no']))),
        //  DataCell(Center(child: Text(itemData[i]['heat_no']))),
          DataCell(Center(child: Text(itemData[i]['qty_used']))),
          DataCell(showEditIcon: true, onTap: () async {

            SharedPreferences prefs = await SharedPreferences.getInstance();
            prefs.setBool('editAddOn', true);
            prefs.setBool('createAddOn', false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AddRawMaterailCoil(itemData: itemData, index: i),
              ),
            ).then((value) {
              setState(() {
                updateList(i);
              });
            });
          }, Center(child: Text('Edit'))),
        ]));
      }
    });
  }



  Future<void> _selectDate(BuildContext context, int status) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2015, 8),
        lastDate: DateTime(2101));
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        transactionDate = formatDate(selectedDate, [yyyy, '-', mm, '-', dd,]);
        print(transactionDate.toString());
        if(status==1){
          String strfrom=DateFormat('hh:mm:ss').format(DateTime.now());
          fromDate = transactionDate.toString()+" "+strfrom;
        }
        else{
          String strEnd=DateFormat('hh:mm:ss').format(DateTime.now());
          endDate = transactionDate.toString()+" "+strEnd;
        }


      });
    }
  }


  Future<void> _selectEndDate(BuildContext context, int status) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedEndDate,
        firstDate: DateTime(2015, 8),
        lastDate: DateTime(2101));
    if (picked != null && picked != selectedEndDate) {
      setState(() {
        selectedEndDate = picked;
       // transactionDate = formatDate(selectedDate, [yyyy, '-', mm, '-', dd,]);
       // print(transactionDate.toString());
        String strEnd=DateFormat('hh:mm:ss').format(DateTime.now());
        endDate = formatDate(selectedEndDate, [yyyy, '-', mm, '-', dd,]).toString()+" "+strEnd;


      });
    }
  }
  @override
  void initState() {
    super.initState();

    getStringValuesSF();

  }

  getStringValuesSF() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    //Return String
    strToken= prefs.getString('userToken')??'';
    strUserID= prefs.getString('strUserID')??'';
    gettingItemValues();
    getItemCode();
    getProjects();
    setState(() {

    });
  }


  Future<void> gettingItemValues() async {
    Dio dio = Dio();
    Response response = await dio.get(
      BaseURL.getLastPipe +
          'sid=' +
          strToken +
          '&user_id=' +
          strUserID,
    );

    // Check if the request was successful (status code 200)
    if (response.statusCode == 200) {
      // Parse the JSON data
      Map<String, dynamic> responseData = response.data;
      lastPipeNumber.text = responseData['data']['response']['last_pipe_no'];


      setState(() {

      });

    } else {
      // Handle the case where the request was not successful
      print('Request failed with status code: ${response.statusCode}');
    }

  }
  Future<void> getItemCode() async {
    print(BaseURL.getPipeSize + 'sid=' + strToken);
    Dio dio = Dio();
    Response response = await dio.get(
      // BaseURL.getItemGroup+'Type=Role&PartyId='+strLoginId,
      BaseURL.getPipeSize + 'sid=' + strToken,
    );
    try {
      var resData = response.data['data'];
      var strStatus = resData['status'];
      print(strStatus);
      if (strStatus == 'Success') {
        itemGroupModel = ItemGroupModel.fromJson(response.data);
        setState(() {
          for (var i = 0; i < itemGroupModel!.data!.response!.length; i++) {
            itemListName.add(itemGroupModel?.data?.response?[i].label ?? '');
            itemListId.add(itemGroupModel?.data?.response?[i].value ?? '');
          }
        });
      } else {
        setState(() {});
      }
    } on DioError catch (e) {
      print(e.response?.data);
      print(e.response?.headers);
    }
  }

  Future<void> getProjects() async {
    print(BaseURL.getProjects + 'sid=' + strToken);
    Dio dio = Dio();
    Response response = await dio.get(
      // BaseURL.getItemGroup+'Type=Role&PartyId='+strLoginId,
      BaseURL.getProjects + 'sid=' + strToken,
    );
    try {
      var resData = response.data['data'];
      var strStatus = resData['status'];
      print(strStatus);
      if (strStatus == 'Success') {
        projectModel = ProjectModel.fromJson(response.data);
        setState(() {
          for (var i = 0; i < projectModel!.data!.response!.length; i++) {
            projectListName.add(projectModel?.data?.response?[i].label ?? '');
            projectListId.add(projectModel?.data?.response?[i].value ?? '');
          }
        });
      } else {
        setState(() {});
      }
    } on DioError catch (e) {
      print(e.response?.data);
      print(e.response?.headers);
    }
  }

  Future<void> createItem() async {


    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Center(
            child: CircularProgressIndicator(
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation(appColor),
              strokeWidth: 3,
            ),
          );
        });

    var bodyCreate =  {

      "sid": strToken,
      "user_id": strUserID,
      "data":{
        "start_time": fromDate,
        "end_time": endDate,
        "pipe_length": pipeLength.text,
        "pipe_size": userTypeId,
        "new_pipe_no": newPipeNumber.text,
        "u_no": uNumber.text,
        "pipe_body": pipeBody.text,
        "pipe_te": pipeTe.text,
        "pipe_pd": pipePD.text,
        "pipe_od": pipeOD.text,
        "pipe_ra": pipeRA.text,
        "pipe_ra": pipeRA.text,
        "project": projetId,
        "used_coils": itemData,
      }
    };
    print(BaseURL.createPipeManufacturing);
    print(bodyCreate.toString());

    Dio dio = Dio();
    Response response = await dio.post(
        BaseURL.createPipeManufacturing,
        data:jsonEncode(bodyCreate),
        options: Options(
          followRedirects: false,
          validateStatus: (status) {
            return status! < 500;
          },
        )
    );
    try{

      Navigator.pop(context);
      var resData = response.data['data'];
      var strStatus = resData['status'];
      print(strStatus);
      if (strStatus == 'Success') {
        Fluttertoast.showToast(
          msg: 'Pipe Created',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.of(context).pop();
      } else {
        Fluttertoast.showToast(
          msg: resData['message'],
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    }
    on DioError catch (e) {
      print(e.response?.data);
      print(e.response?.headers);
    }

  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    return Scaffold(
      body: Scaffold(
          appBar: AppBar(
            toolbarHeight: 60,
            elevation: 0,
            centerTitle: true,
            backgroundColor: kBlackColor,
            leading: InkWell(
                customBorder: new CircleBorder(),
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Image.asset(
                    'assets/images/back_icon.png',
                    color: Colors.white,
                    height: 15.0,
                    width: 10.0,
                  ),
                )),
            title: Text(
              AppLocalizations.of(context)?.pipe_manu??"",
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto'),
            ),
          ),
          body: Stack(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: 0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            top: 20.0, left: 20.0, right: 20.0, bottom: 20.0),
                        child: Column(children: [
                          const SizedBox(height: 20.0),
                          GestureDetector(
                            onTap: () {
                              _selectDate(context, 1);
                            },
                            child: Padding(
                              padding: EdgeInsets.only(right: 0),
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.black38),
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(3))),
                                margin: EdgeInsets.symmetric(horizontal: 0),
                                child: TextField(
                                  enabled: false,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                    fontFamily: 'OpenSans',
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                      prefixIcon: Icon(Icons.date_range,
                                          color: kBlackColor),
                                      border: OutlineInputBorder(
                                          borderSide:
                                          BorderSide(color: appColor)),
                                      labelText: fromDate),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20,),
                          GestureDetector(
                            onTap: () {
                              _selectEndDate(context, 2);
                            },
                            child: Padding(
                              padding: EdgeInsets.only(right: 0),
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.black38),
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(3))),
                                margin: EdgeInsets.symmetric(horizontal: 0),
                                child: TextField(
                                  enabled: false,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                    fontFamily: 'OpenSans',
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                      prefixIcon: Icon(Icons.date_range,
                                          color: kBlackColor),
                                      border: OutlineInputBorder(
                                          borderSide:
                                          BorderSide(color: appColor)),
                                      labelText: endDate),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20,),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: lastPipeNumber,
                              readOnly: true,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Last Pipe Number'),
                            ),
                          ),
                          SizedBox(height: 20,),
                          Container(

                            decoration: BoxDecoration(
                                color: Colors.white,

                                borderRadius: BorderRadius.all(Radius.circular(3))
                            ),
                            margin: EdgeInsets.symmetric(horizontal: 0),
                            child: DropdownSearch<String>(
                              items: itemListName,
                              popupProps: PopupProps.menu(
                                showSearchBox: true,
                              ),
                              dropdownButtonProps: DropdownButtonProps(color: Colors.black,),
                              dropdownDecoratorProps: DropDownDecoratorProps(
                                textAlignVertical: TextAlignVertical.center,

                              ),
                              onChanged: (value) {
                                setState(() {
                                  initialValue = value.toString();
                                  for(int i=0;i<itemListName.length;i++){
                                    if(initialValue==itemListName[i]){
                                      userTypeId=itemListId[i];
                                    }
                                  }
                                  print(initialValue);
                                  print(userTypeId);

                                  setState(() {
                                    itemName.text=initialValue;
                                  });

                                });
                              },
                              selectedItem: initialValue,
                            ),
                          ),

                          SizedBox(height: 20,),
                          Container(

                            decoration: BoxDecoration(
                                color: Colors.white,

                                borderRadius: BorderRadius.all(Radius.circular(3))
                            ),
                            margin: EdgeInsets.symmetric(horizontal: 0),
                            child: DropdownSearch<String>(
                              items: projectListName,
                              popupProps: PopupProps.menu(
                                showSearchBox: true,
                              ),
                              dropdownButtonProps: DropdownButtonProps(color: Colors.black,),
                              dropdownDecoratorProps: DropDownDecoratorProps(
                                textAlignVertical: TextAlignVertical.center,

                              ),
                              onChanged: (value) {
                                setState(() {
                                  initialProject = value.toString();
                                  for(int i=0;i<projectListName.length;i++){
                                    if(initialProject==projectListName[i]){
                                      projetId=projectListId[i];
                                    }
                                  }
                                  print(initialProject);
                                  print(projetId);

                                  setState(() {
                                   // itemName.text=initialProject;
                                  });

                                });
                              },
                              selectedItem: initialProject,
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipeLength,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe Length'),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: newPipeNumber,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'New Pipe Number'),
                            ),
                          ),

                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: uNumber,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'U.No'),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipeBody,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe Body'),
                            ),
                          ),


                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipeTe,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe TE'),
                            ),
                          ),

                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipePD,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe PD'),
                            ),
                          ),


                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipeOD,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe OD'),
                            ),
                          ),


                          const SizedBox(height: 20.0),
                          Container(
                            height: 50,
                            child: TextField(
                              controller: pipeRA,
                              decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide(color: kBlackColor)
                                  ),
                                  labelText: 'Pipe RA'),
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          Visibility(
                            visible: true,
                            child: Card(
                              elevation: 1,
                              //color: Colors.greenAccent[100],
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                // height: 500,
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    children: [
                                      //SizedBox
                                       Align(
                                        alignment: Alignment.topLeft,
                                        child: Text(
                                          AppLocalizations.of(context)?.coils??"",
                                          style: TextStyle(
                                            fontSize: 20,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                          ), //Textstyle
                                        ),
                                      ), //Text
                                      const SizedBox(
                                        height: 10,
                                      ), //SizedBox
                                      SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: DataTable(
                                              showCheckboxColumn: false,
                                              sortAscending: true,
                                              border: const TableBorder(
                                                top:  BorderSide(width: 1,color: Colors.grey),
                                                left:  BorderSide(width: 1,color: Colors.grey),
                                                right:  BorderSide(width: 1,color: Colors.grey),
                                                bottom:  BorderSide(width: 1,color: Colors.grey),
                                                verticalInside:  BorderSide(width: 1,color: Colors.grey),

                                              ),
                                              columns: [
                                                // DataColumn(
                                                //   label: Text('No'),
                                                // ),
                                                DataColumn(
                                                  label: Text('Coil'),
                                                ),
                                                /*DataColumn(
                                                  label: Container(
                                                    child: Text('Heat Nos'),
                                                  ),
                                                ),*/
                                                DataColumn(
                                                  label: Text('Used Qty'),
                                                ),

                                                DataColumn(
                                                  label: IconButton(
                                                    iconSize: 20,
                                                    icon: const Icon(Icons.settings,color: Colors.black26,),
                                                    onPressed: () {
                                                      // ...
                                                    },
                                                  ),
                                                ),
                                              ],
                                              rows: _rowList)
                                      ),//Text
                                      const SizedBox(
                                        height: 10,
                                      ),

                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(top: 30),
                                            child: Container(
                                              // Your Button
                                              height: 40,
                                              width: 110,
                                              child: ElevatedButton(
                                                child:  Text(
                                                  AppLocalizations.of(context)?.add??'',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    color: Colors.white,
                                                    fontFamily: 'OpenSans',
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  // primary: Colors.purple,
                                                  primary: Colors.grey,
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(25)),
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    _addRow();
                                                  });

                                                },
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 20,
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(top: 30),
                                            child: Container(
                                              // Your Button
                                              height: 40,
                                              width: 110,
                                              child: ElevatedButton(
                                                child:  Text(
                                                  AppLocalizations.of(context)?.remove??'',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    color: Colors.white,
                                                    fontFamily: 'OpenSans',
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  // primary: Colors.purple,
                                                  primary: Colors.grey,
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(25)),
                                                ),
                                                onPressed: () {

                                                  setState(() {
                                                    _rowList.removeLast();
                                                    itemData.removeLast();

                                                  });

                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      )//SizedBox

                                    ],
                                  ), //Column
                                ), //Padding
                              ), //SizedBox
                            ),
                          ),

                          const SizedBox(height: 20.0),
                          Visibility(
                            visible: true,
                            child: Padding(
                              padding: EdgeInsets.only(top: 30),
                              child: Container(
                                // Your Button
                                width: double.infinity,
                                height: 45,
                                child: ElevatedButton(
                                  child:  Text(
                                    AppLocalizations.of(context)?.create??'',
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
                                        borderRadius: BorderRadius.circular(25)),
                                  ),
                                  onPressed: () {

                                    if(itemData.length==0){
                                      Fluttertoast.showToast(
                                        msg: 'Add Atleat 1 Coil',
                                        toastLength: Toast.LENGTH_SHORT,
                                        gravity: ToastGravity.BOTTOM,
                                      );
                                    }
                                    else{
                                      createItem();
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),

                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )),
    );
  }
}
