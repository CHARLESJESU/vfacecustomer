import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:vface/importantvariable/variables.dart';
import 'package:vface/loginscreen/loginsqlite/sqlitecodeforlogin.dart';

Future<Map<String, dynamic>> lookupdeviceapi(String? deviceid) async {
  try {
    final payload = {"deviceid": deviceid ?? ""};
    print('🌐 Fetching lookup device with ID: $deviceid');

    final response = await http.post(
      processRequest,
      headers: <String, String>{
        'VMETID':
            'LXtkP+nrdg14ZXMFJ5ZSwmOF2aMnun/dL5yYhy0T03piEBWnxhF7dksO++3ghM9E0AnOprNkAMwJ0IFIzm1KjRAkLqukltjVUPETiwx0C9TvEXfdsMQwzwKtfeJqdEYlo81roXIW6MrOOkYgluAZGHA3QNkN49KQkWfbVkt7oh7xg7JD+kcvj8Ua6omMG39ziFKg5ENrgflGkCrYDyHbF7JLo8mMv0OAk/bAnZQ5nYe1DdtGVfZwMM+5WIN7CgE9X85/Z40veqP9muJ8Rn/qoiKOHvPMIcSv7gIxGIG83UFxK6GN+/a8X/8CYshraDPwvN8APKqWEvM46eytrjcqlA==',
      },
      body: jsonEncode(payload),
    );

    print('🌐 Lookup Device API Status: ${response.statusCode}');

    // Print response body in chunks to avoid truncation
    final responseBody = response.body;
    print("🌐 Lookup Device response length: ${responseBody.length}");

    final decodedResponse = jsonDecode(responseBody);
    final responseData = decodedResponse['responseData'];
    print("🌐 Parsed Device Response: $responseData");

    if (response.statusCode == 200 && responseData != null) {
      // Robust key extraction

      print('Success api access');
    }

    return {
      'statusCode': response.statusCode,
      'body': response.body,
      'success': response.statusCode == 200 && responseData != null,
    };
  } catch (e) {
    print('❌ Error in lookupdeviceapi: $e');
    return {
      'statusCode': 0,
      'body': '',
      'success': false,
      'errorMessage': e is SocketException ? 'Network issue' : 'Unknown error',
    };
  }
}

Future<Map<String, dynamic>> forgetpasswordapi() async {
  try {
    final payload = {
      "emailOrPhone": emailOrPhone ?? '',
      "vpid": vpid ?? 0,
      "vpoid": vpoid ?? 0,
      "vptemplateID": vptemplateID ?? 0,
      "ssoGroupId": ssoGroupId ?? 0,
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    final forgetpasswordresponse = await http
        .post(
          processRequest,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'VMETID':
                'QdWRFxjLomN7fm53tw251rEwBZZs+jZ1f6hmAHWFziyzV3/Mx5iI6cDdYuQlvAxBQwCa/Yc//pkXk94umWd+ebP3/d3P9CkPhJGokxsvGUPAWR02Ep/0lqOpamNbtoEHs/36XdyRR96on5H/BMhFFpusj2T4bhRGjXD25ZrNbJrahSCCNcXx777CRXLFZlPpYVycckr06Q1o75UEb6gDWtCil0A+m94Wm8nkD4QbJJeQ+6g1GY+hvFcBIdTt62r8ip+CMz+ouMs9vDuEisU2DuxyN06UBeb0LhVUVWHSkYeA/s8bq+iaKGPHlh6SEbVn8xYxXbJfT3tcusz0TT5qzA==',
          },
          body: jsonEncode(payload),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Forget password request timed out');
          },
        );

    print(
      '🚗 forgetpasswordresponse Status API Response Status: ${forgetpasswordresponse.statusCode}',
    );
    print('🚗 forgetpasswordresponse Status API Response Status: ${payload}');
    print(
      '🚗 forgetpasswordresponse Status API Response Body: ${forgetpasswordresponse.body}',
    );
    if (forgetpasswordresponse.statusCode == 200) {
      final responseBody = json.decode(forgetpasswordresponse.body);
      final responseBody2 = responseBody["responseData"];
      final responseBody3 = responseBody2["userEntity"];
      print(responseBody3);
      if (responseBody2 != null && responseBody2['userEntity'] != null) {
        forgetpasswordresponseresult = responseBody2['userEntity'];
        print(forgetpasswordresponseresult);
        vmid = forgetpasswordresponseresult?['vmid'] ?? 0;
        vuid = forgetpasswordresponseresult?['vuid'] ?? 0;
        print("🚗🚗🚗🚗🚗$vmid");
        mobileValidateType =
            forgetpasswordresponseresult?['mobileValidateType'] ?? 0;
      } else {
        print('Invalid base URL response structure');
      }
    } else {
      print('Failed to get base URL: ${forgetpasswordresponse.statusCode}');
    }
    return {
      'statusCode': forgetpasswordresponse.statusCode,
      'body': forgetpasswordresponse.body,
      'success': forgetpasswordresponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in tripstatusapi: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<void> baseurl(String? baseurl) async {
  print(processRequest);
  try {
    print(baseurl);
    final response = await http
        .post(
          processRequest,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'VMETID':
                'byrZ4bZrKm09R4O7WH6SPd7tvAtGnK1/plycMSP8sD5TKI/VZR0tHBKyO/ogYUIf4Qk6HJXvgyGzg58v0xmlMoRJABt3qUUWGtnJj/EKBsrOaFFGZ6xAbf6k6/ktf2gKsruyfbF2/D7r1CFZgUlmTmubGS1oMZZTSU433swBQbwLnPSreMNi8lIcHJKR2WepQnzNkwPPXxA4/XuZ7CZqqsfO6tmjnH47GoHr7H+FC8GK24zU3AwGIpX+Yg/efeibwapkP6mAya+5BTUGtNtltGOm0q7+2EJAfNcrSTdmoDB8xBerLaNNHhwVHowNIu+8JZl2QM0F/gmVpB55cB8rqg==',
          },
          body: jsonEncode(<String, String>{"baseURL": baseurl ?? ""}),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Base URL request timed out');
          },
        );
        print("request for baseurl $baseurl");
    print("Base URL completed");
    if (response.statusCode == 200) {
      final responseBody = json.decode(response.body);
      print(responseBody);
      if (responseBody != null && responseBody['result'] != null) {
        baseurlresponsebody = responseBody;
        baseurlresult = responseBody['result'];
        print(baseurlresult);
        vpid = baseurlresult?['vpid'] ?? 0;
        vpoid = baseurlresult?['vpoid'] ?? 0;
        ssoGroupId = baseurlresult?['ssoGroupId'] ?? 0;
        vptemplateID =
            baseurlresult?['vptemplateID'] ??
            baseurlresult?['vptemplateId'] ??
            baseurlresult?['vptemplteID'] ??
            0;
      } else {
        print('Invalid base URL response structure');
      }
    } else {
      print('Failed to get base URL: ${response.statusCode}');
    }
  } catch (e) {
    print('Error in baseurl(): $e');
  }
}

Future<Map<String, dynamic>> otpscreenapi(int mobileotp) async {
  try {
    final payload = {
      "mobileOTP": mobileotp,
      "vmid": vmid ?? 0,
      "vpid": vpid ?? 0,
      "vptemplateId": vptemplateID ?? 0,
      "mobileValidationType": mobileValidateType ?? 0,
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    print('Sending OTP payload: ${jsonEncode(payload)}');
    final otpverifyresponse = await http
        .post(
          processRequest,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'VMETID':
                'GmUcLPd+XYnnVfOGKS4KXLDXIwb/n45Q7mAe8q4bhmGyCitXBeT8ieAedPusUt34f2QvqYcNpGUybz1N9gxIadwiUoeEgaZ2NEypQpX1JQLFDshW5eb1Wv0r1V64cn7u9LDAQ9aa4f3fkK21gP6hSrs3sXsb0xu5YAtN0DIZmLdh7OjkCGLY0BUhV//iAmNb29cXjfc2D0dDKnNpauUBFtA0AA0qBJkkL6efHLU8MkR2ivDI1m/yrp5hNgG+KIa4FfaDZ/+qOHfxyar49E5kcD9sHshQfZSVLERswXBAt/E+Y4GhrLVcNrss201tv1E/R1rCTTjktZnQzfze0LXFAw==',
          },
          body: jsonEncode(payload),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('OTP verification request timed out');
          },
        );

    print(
      '🚗 otpverifyresponse Status API Response Status: ${otpverifyresponse.statusCode}',
    );
    print('🚗 otpverifyresponse Status API Response Status: ${payload}');
    print(
      '🚗 otpverifyresponse Status API Response Body: ${otpverifyresponse.body}',
    );
    if (otpverifyresponse.statusCode == 200) {
      final responseBody = json.decode(otpverifyresponse.body);
      print(responseBody);
      if (responseBody != null && responseBody['responseData'] != null) {
        otpverifyresponseresult = responseBody['responseData'];
        print(otpverifyresponseresult);
      } else {
        print('Invalid base URL response structure');
      }
    } else {
      print('Failed to get base URL: ${otpverifyresponse.statusCode}');
    }
    return {
      'statusCode': otpverifyresponse.statusCode,
      'body': otpverifyresponse.body,
      'success': otpverifyresponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in tripstatusapi: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> setpasswordapi(String? password) async {
  try {
    final payload = {
      "vmid": vmid ?? 0,
      "vuid": vuid ?? 0,
      "password": password ?? "",
      "vptemplateid": vptemplateID ?? 0,
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    print('Sending OTP payload: ${jsonEncode(payload)}');
    final changepasswordresponse = await http.post(
      processRequest,
      headers: <String, String>{
        'VMETID':
            'aD4Z+enT2caurgFinTRqwwoIEcroxX87CSQpXg7C1BxiMRgr3WUo7YdGKgvWJWLB508/zo/EGDjNZ0CTl9ymrUuFYnrcv4qytu8NJ6TKlUfdyb3FKjRWXv31e41B/iZ31Zq/iw7eXi2PwuhZa0jEYTybhc1O8xicUFQ8QDjy/MHV4LL6614g5X/6lJVd7n0S6K+rXl/WuuPXv/7J3+v0bZ6XkBwqRSaamX+FPOR3Qx4BbY/Ijsk4lXVC6tcmDd2kmE+pndE6k9GaN7A+c59tHc0HJM0hOBlj4gcpRx6EjLIRspQ/dI47nfEwqDFcPiHliVRK3QvFFze7M4WK81/Xnw==',
      },
      body: jsonEncode(payload),
    );

    print(
      '🚗 changepasswordresponse Status API Response Status: ${changepasswordresponse.statusCode}',
    );
    print('🚗 changepasswordresponse Status API Response Status: ${payload}');
    print(
      '🚗 changepasswordresponse Status API Response Body: ${changepasswordresponse.body}',
    );

    return {
      'statusCode': changepasswordresponse.statusCode,
      'body': changepasswordresponse.body,
      'success': changepasswordresponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in changepasswordresponse: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> changepasswordapi(
  String? oldpassword,
  String? newpassword,
) async {
  try {
    final payload = {
      "vuid": globalloginData?['vuid'] ?? 0,
      "mobileNumber": globalloginData?['mobile_number'] ?? '',
      "password": oldpassword,
      "newpassword": newpassword,
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    print('Sending OTP payload: ${jsonEncode(payload)}');
    print(globalloginData?['vsid']);
    final changepasswordresponse = await http.post(
      processSessionRequest,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'VMETID':
            'mAgpajsKo9pVRfBicuVsGkzZG986GWPpxfGpbR9A2ysD1WGBMyqj2gL4NTftf7VABJvOG5KZ9iTW4ybk3oYbnO32oL+b08Ba9MW5pRlI6HaDbOb9pU4iH4VxGB79hQS+27ZzZuTOa9a4e8FrO3ASPC4B21zbSa19fJg1elJ/QK/PkA435B0vpMPKmp4vxfy0/tOEuO3yk5OuykSdwjBHoylNcqeZ2YeUaKeO5W9RwdfKDNMA50GTKxK80PrNQ7RlHJHuYH1NuO84hOvinlrITWc/+MPut0ePT14GyygBCVhRfWioIp3Qyxd+QENfFgqc7UwX8Q8MWERGf5uybUU1Pg==',
        'VSID': globalloginData?['vsid'] ?? "",
      },
      body: jsonEncode(payload),
    );

    print(
      '🚗 changepasswordresponse Status API Response Status: ${changepasswordresponse.statusCode}',
    );
    print('🚗 changepasswordresponse Status API Response Status: ${payload}');
    print(
      '🚗 changepasswordresponse Status API Response Body: ${changepasswordresponse.body}',
    );

    return {
      'statusCode': changepasswordresponse.statusCode,
      'body': changepasswordresponse.body,
      'success': changepasswordresponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in changepasswordresponse: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> loginpageapi(
  String? mobilenumber,
  String? password,
  int? vpid,
) async {
  try {
    await fetchDeviceData();
    print("globalDeviceMap $globalDeviceData");
    print("globalDeviceMap ${globalDeviceData?['vpid']}");
    print("globalDeviceMap ${globalDeviceData?['vptemplateID']}");
    final payload = {"mobileNumber": mobilenumber, "password": password};
    print("🚗🚗🚗🚗🚗 $processRequest");
    print('Sending login payload: ${jsonEncode(payload)}');
    print('Using BASEURL: vface.vframework.in');
    print('Global Device vpid: $vpid');
    final loginpageapiresponse = await http
        .post(
          processRequest,
          headers: <String, String>{
            'DEVICETYPE': '2',
            'Content-Type': 'application/json; charset=UTF-8',
            'VPID': vpid?.toString() ?? '0',
            "BASEURL": "devcpretailer.vframework.in",
            'VPTEMPLATEID': '6',
            'VMETID':
                'jcd3r0UZg4FnqnFKCfAZqwj+d5Y7TJhxN6vIvKsoJIT++90iKP3dELmti79Q+W7aVywvVbhfoF5bdW32p33PbRRTT27Jt3pahRrFzUe5s0jQBoeE0jOraLITDQ6RBv0QoscoOGxL7n0gEWtLE15Bl/HSF2kG5pQYft+ZyF4DNsLf7tGXTz+w/30bv6vMTGmwUIDWqbEet/+5AAjgxEMT/G4kiZifX0eEb3gMxycdMchucGbMkhzK+4bvZKmIjX+z6uz7xqb1SMgPnjKmoqCk8w833K9le4LQ3KSYkcVhyX9B0Q3dDc16JDtpEPTz6b8rTwY8puqlzfuceh5mWogYuA==',
          },
          body: jsonEncode(payload),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Login request timed out');
          },
        );

    print(
      '🚗 loginpageapi Status API Response Status: ${loginpageapiresponse.statusCode}',
    );
    print('🚗 loginpageapi Payload: ${payload}');
    
    // Print full response body in chunks to avoid truncation
    final responseBody = loginpageapiresponse.body;
    print('🚗 loginpageapi Response Body Length: ${responseBody.length}');
    const chunkSize = 800;
    for (var i = 0; i < responseBody.length; i += chunkSize) {
      final end = (i + chunkSize < responseBody.length) ? i + chunkSize : responseBody.length;
      print('🚗 loginpageapi Response Body [${i}-${end}]: ${responseBody.substring(i, end)}');
    }

    return {
      'statusCode': loginpageapiresponse.statusCode,
      'body': loginpageapiresponse.body,
      'success': loginpageapiresponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in loginpageapi: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<void> fetchDeviceData() async {
  final db = await LoginSQLiteHelper.database;
  final List<Map<String, dynamic>> DeviceMaps = await db.query('device_info');
  if (DeviceMaps.isNotEmpty) {
    globalDeviceData = DeviceMaps.first;
  }
  print("globalDeviceData : $globalDeviceData");
}

Future<void> fetchLoginData() async {
  final db = await LoginSQLiteHelper.database;
  final List<Map<String, dynamic>> loginMaps = await db.query('login_data');
  if (loginMaps.isNotEmpty) {
    globalloginData = loginMaps.first;
  }
  print("globalloginData : $globalloginData");
}

Future<Map<String, dynamic>> meetinglistapi() async {
  try {
    final payload = {
      "vmid": globalloginData?['vmid'] ?? 0,
      "meetingStatusId": [1, 2],
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    print(globalloginData?['vsid']);
    final meetinglistapiresponse = await http.post(
      processSessionRequest,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'VMETID':
            'KY1GwUIU++SKDaOggsYcqEu9yHtNkzYLLFh2pxRHB54vYG3RXd9V5BWDnBfJWVRGloecHDVkyLRH4hDi6gUUy8oVs/131NVuwBomHqO520ss7z1lJLKnNnHzd1aJxUqyNOZlQUZ+u7Vz1eE/O1daOkOtHHVWyQh6dRRTWTnXX6xN/2Dh1PfKnCeF1NiL7V6lriBjScL/gJBtfR7TXThyWUCITObCcT06kDOz2sgKwp+zdxTdB+ZqFGFBvVbXb67Mgx5KiHjvv7pMOqdNLzsta086Dzz5lDhWMynxhPX5BaNd0W9DMR53GIEDUeeQzaK77o/JcuoLlK/ynEXJTKJWAg==',
        'VSID': globalloginData?['vsid'] ?? "",
      },
      body: jsonEncode(payload),
    );

    final decodedResponse = jsonDecode(meetinglistapiresponse.body);
    final responseData = decodedResponse['responseData'];
    print("meetinglistapiresponse.body ${meetinglistapiresponse.body}");
    return {
      'statusCode': meetinglistapiresponse.statusCode,
      'body': meetinglistapiresponse.body,
      'responseData': responseData,
      'success':
          meetinglistapiresponse.statusCode == 200 && responseData != null,
    };
  } catch (e) {
    print('❌ Error in meetinglistapi: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> servicelistingapi() async {
  try {
    final payload = {
      "vmid": globalloginData?['vmid'] ?? 0,
      "vptemplateId": globalloginData?['vptemplateID'] ?? 0,
      "unitId": globalloginData?['unitid'] ?? 0,
    };
    print("🚗🚗🚗🚗🚗 $processRequest");
    print(globalloginData?['vsid']);
    final servicelistingapiresponse = await http.post(
      processSessionRequest,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'VMETID':
            'HlvyrHXzmi5dB09nvLNO3TWj65ghuwK5WsFhOcSNmhvhgEJ122LPeJvPWhUbdM4M/Ed9XXoiT1N+jZpjjgRiKzsrdpeBbgfUyHohkaJDJATnZgD/VTlnqSMsneMeTZehR9SBWZFgbldR/wrLoTiZJhCbVA4StFFwVYvPzogDfqO+my2PIXNtWLACu56LbCkV+tN4y/pxPzHOBYwpft9zhmNYKuW7YI6jHod0KQLKCAieljY4HGjZ2Q5uKFXrpK9WheLEdAry/0pF62fzI46RKc88RQE/BDXOLn6sFdpDo6M5g8M7I1Z+WdjIQlwyl6bpaRwNGB0z8m6EoZNUvMdy1Q==',
        'VSID': globalloginData?['vsid'] ?? "",
      },
      body: jsonEncode(payload),
    );

    print(
      '🚗servicelistingapiresponse Status API Response Status: ${servicelistingapiresponse.statusCode}',
    );
    print('🚗 servicelistingapi Payload: ${payload}');
    print(
      '🚗 servicelistingapi Response Body: ${servicelistingapiresponse.body}',
    );

    final decodedResponse = jsonDecode(servicelistingapiresponse.body);
    final responseData = decodedResponse['responseData'];

    return {
      'statusCode': servicelistingapiresponse.statusCode,
      'body': servicelistingapiresponse.body,
      'responseData': responseData,
      'success':
          servicelistingapiresponse.statusCode == 200 && responseData != null,
    };
  } catch (e) {
    print('❌ Error in servicelistingapiresponse: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> lookupwallentbyvmidandvmtypeid(
  int? vmTypeId,
  int? vmId,
) async {
  try {
    final payload = {
      "vmTypeId": vmTypeId ?? 0,
      "vmId": vmId ?? 0,
    };
    print("🚗🚗🚗🚗🚗 $processSessionRequest");
    print('Sending wallet lookup payload: ${jsonEncode(payload)}');

    final walletLookupResponse = await http
        .post(
          processSessionRequest,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'VMETID':
                'RPpDz450kS+Mh08Ej5lWpwtZZfg+GvhaUXEeoIdfzx9B6Pz5GhcdKRZ4KIfhBKrmTW5amxWE24Aw/V1Hrqu8fTOpsjWQVCwSkhG+tkfNNeKXdc+k/izSfZrb+c5yAmNdReIP2p790PW6cT88V+cuOLbWES4AVZOB8hSSLVT6YTd5Jb2krBCeSU0U5wNBuNKWIdrJZ4ThAnmJjizlQUIE9zPQLbJhwmqI91yOF/tIISHpgx5K6HZvaZ7HhWqzNEXjxJR0zYMsVap+HAigWAyK9l7Q9j88gOBGCRtU/OuPYu4OWBIqB7NQGtdtv6Kg6Xupir30sO4drdDXdU89Xu3FHw==',  
          'VSID': globalloginData?['vsid'] ?? "", 
          },
          body: jsonEncode(payload),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Wallet lookup request timed out');
          },
        );

    print(
      '🚗 lookupwallentbyvmidandvmtypeid Status API Response Status: ${walletLookupResponse.statusCode}',
    );
    print(
      '🚗 lookupwallentbyvmidandvmtypeid Response Body: ${walletLookupResponse.body}',
    );

    return {
      'statusCode': walletLookupResponse.statusCode,
      'body': walletLookupResponse.body,
      'success': walletLookupResponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in lookupwallentbyvmidandvmtypeid: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}

Future<Map<String, dynamic>> vcashincreateapi(num transAmount) async {
  try {
    final payload = {
      "platformVendorID": 18,
      "customerName": "Suruthi",
      "customerMobile": "7639496041",
      "customerEmail": "sruthiramesh7978@gmail.com",
      "transAmount": transAmount,
      "transactionTypeID": 1,
      "returnUrl": "string",
      "vcashinmodeId": 1,
      "vcashinmode": "Payments",
      "vcustomerId": 6961,
      "vcashinId": 0
    };

    print('🚗 vcashincreateapi payload: $payload');
    final vcashinResponse = await http
        .post(
          processSessionRequest,
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'VMETID':
                'by9EFeUArm0ui7Z4WZJOp19hOvagf/oVm5Uxav8EfykBEZlKGYjT7pOCMHczepgpeaswmU9vo51432VJ7g29xPNJXkho+CNjnEwxIFt69P4uTHQkp/EKUlvzZ8jg50aL166smMc34s0I2jmGSdNnPIYPOLOQU/hci/k1L+3aNyV+X0WVXRKDK8zWuRkWiVlzqsPX2VJOGhuDaUeWllcFcP1FMmBe+0grOj4z4JaAaP4/1D+m8sr7Er957dYPCc/4bWg1Y7+msIJZ2j/EJRX+a5OpjUPxCoJf+QwVFCnwOHTglJx8YedlI781dKpomy09LXqZsmzc9av2/Q5nHSACTQ==',
            'VSID': globalloginData?['vsid'] ?? "",
          },
          body: jsonEncode(payload),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Vcashin create request timed out');
          },
        );

    print('🚗 vcashincreateapi Status: ${vcashinResponse.statusCode}');
    print('🚗 vcashincreateapi Body: ${vcashinResponse.body}');

    String? paymentBaseUrl;
    if (vcashinResponse.statusCode == 200) {
      try {
        final responseBody = jsonDecode(vcashinResponse.body) as Map<String, dynamic>;
        final responseResult = responseBody['result'];
        if (responseResult is Map<String, dynamic>) {
          paymentBaseUrl = responseResult['baseurl']?.toString();
        }
      } catch (e) {
        print('⚠️ Unable to parse vcashincreateapi baseurl: $e');
      }
    }

    return {
      'statusCode': vcashinResponse.statusCode,
      'body': vcashinResponse.body,
      'baseurl': paymentBaseUrl,
      'success': vcashinResponse.statusCode == 200,
    };
  } catch (e) {
    print('❌ Error in vcashincreateapi: $e');
    return {'statusCode': 0, 'body': 'Error: $e', 'success': false};
  }
}
