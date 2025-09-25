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

  InvitationItemModel({
    required this.id,
    required this.name,
    this.maxDate,
    required this.numberOfUsers,
    required this.prise,
    required this.image,
  });

  factory InvitationItemModel.fromJson(Map<String, dynamic> json) =>
      InvitationItemModel(
        id: json["id"],
        name: Name.fromJson(json["name"]),
        maxDate: json["max_date"],
        numberOfUsers: json["number_of_users"],
        prise: json["prise"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "number_of_users": numberOfUsers,
        "prise": prise,
        "image": image,
      };
}

class Name {
  String nameAr;
  String nameEn;

  Name({
    required this.nameAr,
    required this.nameEn,
  });

  factory Name.fromRawJson(String str) => Name.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Name.fromJson(Map<String, dynamic> json) => Name(
        nameAr: json["name_ar"],
        nameEn: json["name_en"],
      );

  Map<String, dynamic> toJson() => {
        "name_ar": nameAr,
        "name_en": nameEn,
      };
}
