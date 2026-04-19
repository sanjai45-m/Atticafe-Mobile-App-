import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/CustomerModel/update_customer_details_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class UpdateCustomerDetailsProvider with ChangeNotifier {
  UpdateCustomerDetails? updateCustomer;

  Future<bool> updateCustomerDetails(UpdateCustomerDetails custModel, int customerId, File? imageFile,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/Customer/UpdateCustomer/$customerId");
      var request = http.MultipartRequest("POST", url);

      final headers = await jwtTokenAuthorise.getHeaders();
      request.headers.addAll(headers);

      request.fields['firstName'] = custModel.firstName;
      request.fields['lastName'] = custModel.lastName;
      request.fields['email'] = custModel.email;
      request.fields['mobileNumber'] = custModel.mobileNumber.toString();
      request.fields['gender'] = custModel.gender;
      request.fields['dateOfBirth'] = custModel.dateOfBirth!;

      if (imageFile != null) {
        String? mimeType = lookupMimeType(imageFile.path) ?? 'application/octet-stream';

        var file = await http.MultipartFile.fromPath(
          'customerImage',
          imageFile.path,
          contentType: MediaType.parse(mimeType),
        );

        request.files.add(file);
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var decodedResponse = json.decode(responseBody);

      if (response.statusCode == 200) {
        updateCustomer = UpdateCustomerDetails.fromJson(decodedResponse['customer']);
        notifyListeners();
        return true;
      } else {
        ToastService.showError(context,decodedResponse['message'] ?? 'Failed to Update Customer Details');
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while updating Customer Details');
      return false;
    }
  }
}
