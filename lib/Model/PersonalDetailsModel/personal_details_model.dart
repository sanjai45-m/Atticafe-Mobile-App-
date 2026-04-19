
class Personaldetailsmodel{
    final String FirstName;
    final String LastName;
    final String Email;
    final int MobileNumber;
    final String Gender;
    final String DateOfBirth;
    final bool IsReferal;
    final String ReferCode;

    Personaldetailsmodel({ required this.FirstName,
      required this.LastName,
      required this.Email,
      required this.MobileNumber,
      required this.Gender,
      required this.DateOfBirth,
      required this.IsReferal,
      required this.ReferCode});

    Map<String, dynamic> toJson() {
    return {
      "FirstName": FirstName,
      "LastName": LastName,
      "Email": Email,
      "MobileNumber": MobileNumber,
      "Gender": Gender,
      "DateOfBirth": DateOfBirth,
      "IsReferal": IsReferal,
      "ReferCode": ReferCode,
    };
  }
}