class UpcomingEventByEventidModel{
  final int eventId;
  final String title;
  final String description;
  final String startDate;
  final String endDate;
  final String eventLocation;
  final String eventType;
  final String bookingStatus;
  final int bookingId;
  final int adultCount;
  final int childCount;
  final int totalSeats;
  final int availableSeats;
  final String image;
  final String innerImage;
  final String bannerImage;
  final StoreDetails storeDetails;
  final bool isProductOffer;

  UpcomingEventByEventidModel({required this.eventId,required this.title,required this.description,required this.startDate,
    required this.endDate,required this.eventLocation,required this.eventType,required this.bookingStatus,required this.bookingId,required this.adultCount,required this.childCount,required this.totalSeats,
    required this.availableSeats,required this.image,required this.innerImage,required this.bannerImage,required this.storeDetails,
    required this.isProductOffer});

  factory UpcomingEventByEventidModel.fromJson(Map<String, dynamic> json) {
    return UpcomingEventByEventidModel(eventId: json["eventId"],
        title: json["title"],
        description: json["description"],
        startDate: json["startDate"],
        endDate: json["endDate"],
        eventLocation: json["eventLocation"],
        eventType: json["eventType"],
        bookingStatus: json["bookingStatus"],
        bookingId: json["bookingId"],
        adultCount: json["adultCount"],
        childCount: json["childCount"],
        totalSeats: json["totalSeats"],
        availableSeats: json["availableSeats"],
        image: json["image"],
        innerImage: json["innerImage"],
        bannerImage: json["bannerImage"],
        storeDetails: StoreDetails.fromJson(json["storeDetails"]),
        isProductOffer: json["isProductOffer"]);
  }
}

class StoreDetails{
  final int storeId;
  final String storeName;
  final String landmark;
  final String building;
  final String street;
  final String area;
  final String place;
  final String district;
  final String pincode;
  final String state;
  final String country;
  final String emailId;
  final String contactNumber;

  StoreDetails( {required this.storeId, required this.storeName, required this.landmark, required this.building,
    required this.street, required this.area, required this.place, required this.district, required this.pincode,
    required this.state, required this.country, required this.emailId,required this.contactNumber,});

  factory StoreDetails.fromJson(Map<String, dynamic> json) {
    return StoreDetails(
      storeId: json["storeId"],
      storeName: json["storeName"],
      landmark: json["landmark"],
      building: json["building"],
      street: json["street"],
      area: json["area"],
      place: json["place"],
      district: json["district"],
      pincode: json["pincode"],
      state: json["state"],
      country: json["country"],
      emailId: json["emailId"],
      contactNumber: json["contactNumber"].toString(),
    );
  }
}