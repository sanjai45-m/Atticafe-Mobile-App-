class FranchiseEnquiryModels{
  final String occupation;
  final String days;
  final String preferredLocation;
  final String experience;
  final String investmentAmount;
  final String fullName;
  final String phoneNumber;
  final String emailId;

  FranchiseEnquiryModels(
  {
    required this.occupation,
    required this.days,
    required  this.preferredLocation,
    required this.experience,
    required this.investmentAmount,
    required this.fullName,
    required this.phoneNumber,
    required this.emailId
});

  Map<String, dynamic> toJson() {
    return {
      "occupation": occupation,
      "days": days,
      "preferredLocation": preferredLocation,
      "experience": experience,
      "investmentAmount": investmentAmount,
      "fullName": fullName,
      "phoneNumber": phoneNumber,
      "emailId": emailId,
    };
  }
}