import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Model/SelectStoreModel/select_store_model.dart';

class Commonmethod {
  static  List<StoreAddres> storeAddresses = [];
  static String firetoken="";
  static String CustomerId="";
  static int storeidvalue =-1;


  static void reset(){
     storeAddresses = [];
      firetoken="";
     CustomerId="";
      storeidvalue =-1;
  }





  static void initializeAddresses(List<dynamic> jsonList) {
    storeAddresses = jsonList.map((json) => StoreAddres.fromJson(json)).toList();
  }

  static void succestoaster(String msg) {
    Fluttertoast.showToast(
      msg: "  ✅ $msg  ",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor:Colors.black,
      textColor: const Color(0xFFFFFFFF),
      fontSize: 14,
      webBgColor: "linear-gradient(to right, #E8F5E9, #E8F5E9)",
      webPosition: "bottom",
    );

    // Fluttertoast.showToast(
    //   msg: "✔",
    //   toastLength: Toast.LENGTH_SHORT,
    //   gravity: ToastGravity.BOTTOM,
    //   timeInSecForIosWeb: 2,
    //   backgroundColor: Color(0xFFE8F5E9),
    //   textColor: Color(0xFF388E3C),
    //   fontSize: 16,
    //   webBgColor: "linear-gradient(to right, #E8F5E9, #E8F5E9)",
    //   webPosition: "bottom",
    // );
  }

  static void failuretoaster(String msg) {
    Fluttertoast.showToast(
      msg: "  ❌ $msg  ",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor:Colors.black,
      textColor: const Color(0xFFFFFFFF),
      fontSize: 14.0,
      webBgColor: "linear-gradient(to right, #FFEBEE, #FFEBEE)",
      webPosition: "bottom",
    );
  }

  static void errortoaster(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor: const Color(0xFFFFEBEE),
      textColor: const Color(0xFFD32F2F),
      fontSize: 12.0,
      webBgColor: "linear-gradient(to right, #FFEBEE, #FFEBEE)",
      webPosition: "bottom",
    );
    //
    // Fluttertoast.showToast(
    //   msg: "❗",
    //   toastLength: Toast.LENGTH_SHORT,
    //   gravity: ToastGravity.BOTTOM,
    //   timeInSecForIosWeb: 2,
    //   backgroundColor: Color(0xFFFFEBEE),
    //   textColor: Color(0xFFD32F2F),
    //   fontSize: 16.0,
    //   webBgColor: "linear-gradient(to right, #FFEBEE, #FFEBEE)",
    //   webPosition: "bottom",
    // );
  }
}

class logsettings{
  static int production =0;
  static int  debug =1;
}