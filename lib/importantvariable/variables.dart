import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

Map? baseurlresponsebody;
Map? baseurlresult;
String? mainbaseurl;
Map? changepasswordresponseresult;
Map? otpverifyresponseresult;
Map? forgetpasswordresponseresult;
Map? loginresponsebody;
Map? loginresult;
Map? globalloginData;
String? productionHouse;
String? projectId;
String? phonenumber;
String? managerName;
String? registeredMovie;
int? productionTypeId;
TextEditingController loginmobilenumber = TextEditingController();
TextEditingController loginpassword = TextEditingController();
int? vmid;
int? vuid;
int? mobileValidateType;
int? vpid;
int? vpoid;
int? vbpid;
int? ssoGroupId;
int? vptemplateID;
String? emailOrPhone;
String hosteliaproductionbaseurl = "myadmin.hostelian.com"; //main
String hosteliadevbaseurl = "hostelian.vframework.in";
String hosteliprobaseurl = "myadmin.hostelian.com";
final processRequest = Uri.parse(
  'https://vgate.vframework.in/vgateapi/processRequest',
);
final processSessionRequest = Uri.parse(
  'https://vgate.vframework.in/vgateapi/processSessionRequest',
);
String hostelialogo = 'assets/Vlabs Logo.png';
