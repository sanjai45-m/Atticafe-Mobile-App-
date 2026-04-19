import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../Reuse/app_textstyle.dart';
import '../Reuse/reuse_indicator.dart';

class PDFViewerScreen extends StatefulWidget {
  final String filePath;

  const PDFViewerScreen({Key? key, required this.filePath}) : super(key: key);

  @override
  _PDFViewerScreenState createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  int? _totalPages;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {}); // Ensure UI rebuild
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double pdfHeight = screenHeight * 0.6;

    return Scaffold(
      backgroundColor: const Color(0xffF6F6F6),
      appBar: AppBar(
        title:  Text('Invoice',
          style: AppTextStyles.title(
            fontSize:DeviceUtils.isTablet(context) ? MediaQuery.of(context).size.width * 0.035: MediaQuery.of(context).size.width * 0.055,

          ),),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          GestureDetector(
            onTap: _isSharing
                ? null
                : () async {
                    setState(() => _isSharing = true);
                    await Share.shareXFiles([XFile(widget.filePath)],
                      text: 'Check out this invoice',);
                    setState(() => _isSharing = false);
                  },
            child: const Padding(
              padding: EdgeInsets.only(right: 25.0, top: 5),
              child: Icon(Icons.share, color: Colors.black, size: 25, weight: 900),
            ),
          ),

        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [

              if (!_hasError)
                Container(
                  height: pdfHeight,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PDFView(
                        filePath: widget.filePath,
                        fitPolicy: FitPolicy.WIDTH,
                        autoSpacing: true,
                        pageFling: true,
                        enableSwipe: true,
                        onRender: (pages) {
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                                _totalPages = pages;
                              });
                            }
                          });
                        },
                      )
                  ),
                ),


              if (_hasError)
                const Expanded(
                  child: Center(
                    child: Text(
                      "Failed to load PDF.",
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ),
                ),
            ],
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: buildCustomCircularProgressIndicator(),
                ),
              ),
            ),
        ],
      )
    );
  }
}

