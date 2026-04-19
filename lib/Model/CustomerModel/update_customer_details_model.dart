class UpdateCustomerDetails{
  final String firstName;
  final String lastName;
  final String email;
  final int mobileNumber;
  final String gender;
  final String? dateOfBirth;
  final String image;

  UpdateCustomerDetails({ required this.firstName, required this.lastName,
    required this.email, required this.mobileNumber, required this.gender,  this.dateOfBirth, required this.image});


  factory UpdateCustomerDetails.fromJson(Map<String, dynamic> json) {
    return UpdateCustomerDetails(
      firstName: json["firstName"],
      lastName: json["lastName"],
      email: json["email"],
      mobileNumber: json["mobileNumber"],
      gender: json["gender"],
      dateOfBirth: json["dateOfBirth"],
      image: json["image"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "mobileNumber": mobileNumber,
      "gender": gender,
      "dateOfBirth": dateOfBirth,
      "image": image,
    };
  }
}