class StoreSelectModel {
  final int storeId;
  final String storeName;
  final bool isGSt;
  final String emailId;
  final String pointOfContact;
  final int contactNumber;
  final int secondaryContactNumber;
  final String description;
  final List<StoreAccounts> storeAccounts;
  final List<StoreAddres> storeAddresses;
  final List<StoreIvs> storeIvs;
  final List<StoreTimings> storeTimings;
  final List<StoreAmenities> storeAmenities;

  StoreSelectModel(
      {
        required this.storeId,
        required this.storeName,
        required this.isGSt,
        required this.emailId,
        required this.pointOfContact,
        required this.contactNumber,
        required this.secondaryContactNumber,
        required this.description,
        required  this.storeAccounts,
        required this.storeAddresses,
        required this.storeIvs,
        required this.storeTimings,
        required this.storeAmenities
      });

  factory StoreSelectModel.fromJson(Map<String, dynamic> json) {
    return StoreSelectModel(
      storeId:json["storeId"],
      storeName: json["storeName"],
      isGSt: json["isGSt"],
      emailId: json["emailId"],
      pointOfContact: json["pointOfContact"],
      contactNumber: json["contactNumber"],
      secondaryContactNumber: json["secondaryContactNumber"],
      description: json["description"],
      storeAccounts:(json['storeAccounts'] as List)
          .map((data) => StoreAccounts.fromJson(data))
          .toList(),
      storeAddresses: (json['storeAddresses'] as List)
          .map((data) => StoreAddres.fromJson(data))
          .toList(),
      storeIvs: (json['storeIvs'] as List)
          .map((data) => StoreIvs.fromJson(data))
          .toList(),
      storeTimings:(json['storeTimings'] as List)
          .map((data) => StoreTimings.fromJson(data))
          .toList(),
      storeAmenities:(json['storeAmenities'] as List)
          .map((data) => StoreAmenities.fromJson(data))
          .toList(),
    );
  }
}

class StoreAccounts{
  final int storeAccountId;
  final String accountNumber;
  final String bankName;
  final String ifsccode;
  final String accountHolder;
  final int storeId;
  final String storeName;

  StoreAccounts({
    required this.storeAccountId,required this.accountNumber,required this.bankName,
    required this.ifsccode,required this.accountHolder,required this.storeId,required this.storeName
  });

  factory StoreAccounts.fromJson(Map<String, dynamic> json) {
    return StoreAccounts(
      storeAccountId: json["storeAccountId"],
      accountNumber:json["accountNumber"],
      bankName: json["bankName"],
      ifsccode: json["ifsccode"],
      accountHolder: json["accountHolder"],
      storeId:json["storeId"],
      storeName: json["storeName"],
    );
  }
}

class StoreAddres{
  final int storeAddressId;
  final String building;
  final String street;
  final String area;
  final String place;
  final String landmark;
  final String state;
  final String country;
  final String pincode;
  final String latitude;
  final String longitude;

  StoreAddres({
    required this.storeAddressId,required this.building,required this.street,required this.area,
    required this.place,required this.landmark,required this.state,required this.country,required this.pincode,
    required this.latitude,required this.longitude
  });

  factory StoreAddres.fromJson(Map<String, dynamic> json) {
    return StoreAddres(
      storeAddressId:json["storeAddressId"],
      building: json["building"],
      street: json["street"],
      area: json["area"],
      place: json["place"],
      landmark: json["landmark"],
      state: json["state"],
      country: json["country"],
      pincode: json["pincode"],
      latitude: json["latitude"],
      longitude: json["longitude"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "storeAddressId": storeAddressId,
      "building": building,
      "street": street,
      "area": area,
      "place": place,
      "landmark": landmark,
      "state": state,
      "country": country,
      "pincode": pincode,
      "latitude": latitude,
      "longitude": longitude,
    };
  }
}

class StoreIvs{
  final int storeIvId;
  final String storeName;
  final String image;
  final String video;
  final String title;
  final String description;
  final String details;

  StoreIvs({
    required this.storeIvId,required this.storeName,required this.image,required this.video,required this.title,
    required this.description,required this.details
  });

  factory StoreIvs.fromJson(Map<String, dynamic> json) {
    return StoreIvs(
      storeIvId:json["storeIvId"],
      storeName: json["storeName"],
      image: json["image"],
      video: json["video"],
      title: json["title"],
      description: json["description"],
      details: json["details"],
    );
  }

}

class StoreTimings{
  final int storeTimingId;
  final String storeName;
  final int storeId;
  final String startTime;
  final String endTime;

  StoreTimings({
    required this.storeTimingId,required this.storeName,required this.storeId,required this.startTime,
    required this.endTime
  });

  factory StoreTimings.fromJson(Map<String, dynamic> json) {
    return StoreTimings(
      storeTimingId:json["storeTimingId"],
      storeName: json["storeName"],
      storeId: json["storeId"],
      startTime: json["startTime"],
      endTime: json["endTime"],
    );
  }
}

class StoreAmenities{
  final int storeAmenitiesId;
  final int storeId;
  final String storename;
  final int amenityId;
  final String storeAmenities;

  StoreAmenities({
    required this.storeAmenitiesId,required this.storeId,required this.storename,
    required this.amenityId,required this.storeAmenities
  });

  factory StoreAmenities.fromJson(Map<String, dynamic> json) {
    return StoreAmenities(
      storeAmenitiesId:json["storeAmenitiesId"],
      storeId: json["storeId"],
      storename: json["storename"],
      amenityId: json["amenityId"],
      storeAmenities: json["storeAmenities"],
    );
  }
}