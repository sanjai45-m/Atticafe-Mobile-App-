import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../../UrlConfig/baseurl.dart';
import '../../../UrlConfig/jwt.dart';
import '../../CommonMethods/common_methods.dart';
import '../../UI/pdf_viewer_page.dart';
import '../../toasterr/toasterr/toast_service.dart';


class GetOrderSummaryDownload with ChangeNotifier {
  String? invoicePath;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchOrderSummaryDownload(int orderid) async {
    final url = "${Baseurl.Apiurl}api/Order/GetInvoicePath/$orderid";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['path'] != null) {
          invoicePath = data['path'];
        } else {
          throw Exception('Invalid response: Missing path field');
        }
      } else {
        throw Exception(data['message'] ?? 'Failed to load Order Summary Download details');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Order Summary Download details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}


Future<void> downloadInvoice(BuildContext context, int orderId) async {
  final orderSummaryProvider = Provider.of<GetOrderSummaryDownload>(context, listen: false);

  try {
    await orderSummaryProvider.FetchOrderSummaryDownload(orderId);

    if (orderSummaryProvider.invoicePath != null) {
      final downloadUrl = Baseurl.Apiurl + orderSummaryProvider.invoicePath!;
      final response = await http.get(Uri.parse(downloadUrl));

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final fileName = "invoice_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf";
        final filePath = "${tempDir.path}/$fileName";
        final file = File(filePath);

        await file.writeAsBytes(response.bodyBytes);

        await Future.delayed(Duration(milliseconds: 500));
        if (await file.exists()) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PDFViewerScreen(filePath: filePath),
            ),
          );
        } else {
          ToastService.showError(context,"PDF file not available yet.");
        }

      } else {
        throw Exception('Failed to Show invoice');
      }
    } else {
      throw Exception('Invoice path not found');
    }
  } catch (error) {
    String errorMessage = "Invoice not found.";

    if (error is SocketException) {
      errorMessage = "No internet connection. Please check your network and try again.";
    } else if (error is HttpException) {
      errorMessage = "Failed to fetch invoice. Server error occurred.";
    } else if (error is FormatException) {
      errorMessage = "Invalid response received. Please try again later.";
    } else if (error is FileSystemException) {
      errorMessage = "Failed to save the file. Please check your storage permissions.";
    } else if (error.toString().contains("path not found")) {
      errorMessage = "Invoice file path is missing. Please contact support.";
    }

    ToastService.showError(context,errorMessage);
  }
}


// Future<void> downloadInvoice(BuildContext context, int orderId) async {
//   final orderSummaryProvider = Provider.of<GetOrderSummaryDownload>(context, listen: false);
//
//   try {
//     await orderSummaryProvider.FetchOrderSummaryDownload(orderId);
//
//     if (orderSummaryProvider.invoicePath != null) {
//       final downloadUrl = Baseurl.Apiurl + orderSummaryProvider.invoicePath!;
//       final response = await http.get(Uri.parse(downloadUrl));
//
//       if (response.statusCode == 200) {
//         final downloadsDir = Directory('/storage/emulated/0/Download');
//         final filePath = "${downloadsDir.path}/${orderSummaryProvider.invoicePath!.split('/').last}";
//         final file = File(filePath);
//         print('Invoice Path: $filePath');
//
//         if (await file.exists()) {
//           try {
//             await file.delete();
//             print('Previous file deleted successfully');
//           } catch (e) {
//             print('Failed to delete file: $e');
//           }
//         } else {
//           print("No existing file found. Skipping deletion.");
//         }
//
//         await file.writeAsBytes(response.bodyBytes);
//         Commonmethod.succestoaster('Invoice saved successfully in your Downloads directory');
//       } else {
//         throw Exception('Failed to download invoice');
//       }
//     } else {
//       throw Exception('Invoice path not found');
//     }
//   } catch (error) {
//     Commonmethod.failuretoaster('Error: $error');
//   }
// }

// Future<void> downloadInvoice(BuildContext context, int orderId) async {
//   final orderSummaryProvider = Provider.of<GetOrderSummaryDownload>(context, listen: false);
//
//   try {
//     await orderSummaryProvider.FetchOrderSummaryDownload(orderId);
//
//     if (orderSummaryProvider.invoicePath != null) {
//       final downloadUrl = Baseurl.Apiurl + orderSummaryProvider.invoicePath!;
//       final response = await http.get(Uri.parse(downloadUrl));
//
//       if (response.statusCode == 200) {
//         final downloadsDir = Directory('/storage/emulated/0/Download');
//         final filePath = "${downloadsDir.path}/${orderSummaryProvider.invoicePath!.split('/').last}";
//         final file = File(filePath);
//         print('Invoice Path: $filePath');
//
//         if (await file.exists()) {
//           try {
//             await file.delete();
//             print('Previous file deleted successfully');
//           } catch (e) {
//             print('Failed to delete file: $e');
//           }
//         } else {
//           print("No existing file found. Skipping deletion.");
//         }
//
//         await file.writeAsBytes(response.bodyBytes);
//         Commonmethod.succestoaster('Invoice saved successfully in your Downloads directory');
//       } else {
//         throw Exception('Failed to download invoice');
//       }
//     } else {
//       throw Exception('Invoice path not found');
//     }
//   } catch (error) {
//     Commonmethod.failuretoaster('Error: $error');
//   }
// }

