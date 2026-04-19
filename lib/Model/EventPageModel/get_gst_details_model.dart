class GetGstDetailsModel{
  final int gstId;
  final String gstName;
  final String sgst;
  final String cgst;
  final String totalGst;

  GetGstDetailsModel({
    required this.gstId,required this.gstName,required this.sgst,required this.cgst,required this.totalGst
});

  factory GetGstDetailsModel.fromJson(Map<String, dynamic> json) {
    return GetGstDetailsModel(
      gstId: json["gstId"],
      gstName: json["gstName"],
      sgst: json["sgst"],
      cgst: json["cgst"],
      totalGst: json["totalGst"],
    );
  }
}