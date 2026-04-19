import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/PersonalDetailsModel/personal_details_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class Personaldetailsapi with ChangeNotifier {
  Future<bool> personaldetailsapi(Personaldetailsmodel detailMod, File? customerImage,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/Customer/CreateCustomer");
      var request = http.MultipartRequest('POST', url);
      request.fields['FirstName'] = detailMod.FirstName;
      request.fields['LastName'] = detailMod.LastName;
      request.fields['Email'] = detailMod.Email;
      request.fields['MobileNumber'] = detailMod.MobileNumber.toString();
      request.fields['Gender'] = detailMod.Gender;
      request.fields['DateOfBirth'] = reformatDate(detailMod.DateOfBirth);
      request.fields['IsReferal'] = detailMod.IsReferal.toString();
      request.fields['ReferCode'] = detailMod.ReferCode;

      if (customerImage != null) {
        String? mimeType = lookupMimeType(customerImage.path);
        mimeType ??= 'application/octet-stream';
        var file = await http.MultipartFile.fromPath(
          'customerImage',
          customerImage.path,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      } else {
        request.files.add(http.MultipartFile.fromBytes(
          'customerImage',[],
          filename: 'placeholder',
        ));
      }

      final headers = await jwtTokenAuthorise.getHeaders();
      request.headers.addAll(headers);

      var response = await request.send();
      final responseString = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> parsedJson = json.decode(responseString);

        final FlutterSecureStorage secureStorage = FlutterSecureStorage();
        String? rawCookies = response.headers['set-cookie'];
        if (rawCookies != null && rawCookies.isNotEmpty) {

          String? authTokenCookie = rawCookies.split(';').firstWhere(
                (cookie) => cookie.startsWith('AuthToken='),
            orElse: () => '',
          );

          if (authTokenCookie.isNotEmpty) {
            String token = authTokenCookie.split('=').last;
            await secureStorage.write(key: 'jwtToken', value: token);
          }
        }

        final int customerId = parsedJson['customer']['customerId'];
        await secureStorage.write(key: 'customerID', value: customerId.toString());
        Commonmethod.CustomerId = customerId.toString();

        await secureStorage.write(key: 'userName', value:
        "${parsedJson['customer']['firstName'][0].toUpperCase()}${parsedJson['customer']['firstName'].substring(1)} "
            "${parsedJson['customer']['lastName'][0].toUpperCase()}${parsedJson['customer']['lastName'].substring(1)}");

        await secureStorage.write(key: 'email', value:  parsedJson['customer']['email'] ?? '');
        await secureStorage.write(key: 'mobileNumber', value: parsedJson['customer']['mobileNumber'].toString() ?? '');

        await secureStorage.write(key: 'firstname', value:  "${parsedJson['customer']['firstName'][0].toUpperCase()}${parsedJson['customer']['firstName'].substring(1)} ");

        notifyListeners();
        return true;
      } else {
        final Map<String, dynamic> errorResponse = json.decode(responseString);
        String errorMessage = errorResponse['message'] ?? "Something went wrong!";
        ToastService.showError(context,errorMessage);
        return false;
      }
    } catch (e) {
      return false;
    } finally {
      notifyListeners();
    }
  }

  String reformatDate(String? dob) {
    if (dob == null || dob.trim().isEmpty) {
      return '';
    }

    final originalFormat = DateFormat('dd/MM/yyyy');
    final desiredFormat = DateFormat('yyyy/MM/dd');

    try {
      DateTime date = originalFormat.parse(dob);
      return desiredFormat.format(date);
    } catch (e) {
      return '';
    }
  }


}
