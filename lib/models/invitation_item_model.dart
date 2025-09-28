import 'dart:convert';

List<InvitationItemModel> invitationItemModelFromJson(String str) =>
    List<InvitationItemModel>.from(
        json.decode(str).map((x) => InvitationItemModel.fromJson(x)));

String invitationItemModelToJson(List<InvitationItemModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InvitationItemModel {
  int id;
  Name name;
  String? maxDate;
  int numberOfUsers;
  String prise;
  String image;
  int discount; // CORRECT: This MUST be an int for calculations.

  InvitationItemModel({
    required this.id,
    required this.name,
    this.maxDate,
    required this.numberOfUsers,
    required this.prise,
    required this.image,
    this.discount = 0, // CORRECT: The default value is the number 0.
  });

  factory InvitationItemModel.fromJson(Map<String, dynamic> json) {
    // This is the robust parsing logic that correctly handles different data types.
    int parsedDiscount = 0; // Default to 0
    final rawDiscount = json["discount"];

    if (rawDiscount is int) {
      parsedDiscount = rawDiscount;
    } else if (rawDiscount is String) {
      // If it's a string, try to parse it. If parsing fails, it remains 0.
      parsedDiscount = int.tryParse(rawDiscount) ?? 0;
    }

    return InvitationItemModel(
      id: json["id"],
      name: Name.fromJson(json["name"]),
      maxDate: json["max_date"],
      numberOfUsers: json["number_of_users"],
      prise: json["prise"],
      image: json["image"],
      discount: parsedDiscount, // CORRECT: Assign the safely parsed int.
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name.toJson(), // Added .toJson()
        "max_date": maxDate,
        "number_of_users": numberOfUsers,
        "prise": prise,
        "image": image,
        "discount": discount,
      };
}

class Name {
  String nameAr;
  String nameEn;

  Name({
    required this.nameAr,
    required this.nameEn,
  });

  factory Name.fromJson(Map<String, dynamic> json) => Name(
        nameAr: json["name_ar"],
        nameEn: json["name_en"],
      );

  Map<String, dynamic> toJson() => {
        "name_ar": nameAr,
        "name_en": nameEn,
      };
}