class GetCustomerDetails{
  final int customerId;
  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String? dateOfBirth;
  final int mobileNumber;
  final String image;


  GetCustomerDetails({required this.customerId, required this.firstName, required this.lastName, required this.email,
    required this.gender,  this.dateOfBirth, required this.mobileNumber, required this.image});

  factory GetCustomerDetails.fromJson(Map<String, dynamic> json) {
    return GetCustomerDetails(
      customerId: json["customerId"],
      firstName: json["firstName"],
      lastName: json["lastName"],
      email: json["email"],
      gender: json["gender"],
      dateOfBirth: json["dateOfBirth"],
      mobileNumber: json["mobileNumber"],
      image: json["image"],
    );
  }
}