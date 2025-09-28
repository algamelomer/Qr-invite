class PartnerHall {
  int id;
  String name;
  String email;
  String phone;
  String? url;
  String desc;
  String longitude;
  String latitude;
  DateTime createdAt;
  DateTime updatedAt;
  List<HallImage> image;

  PartnerHall({
    required this.id,
    required this.name,
    required this.email,
    this.url,
    required this.phone,
    required this.desc,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.updatedAt,
    required this.image,
  });

  factory PartnerHall.fromJson(Map<String, dynamic> json) => PartnerHall(
        id: json["id"],
        name: json["name"],
        email: json["email"],
        phone: json["phone"],
        url: json["url"],
        desc: json["desc"],
        longitude: json["longitude"],
        latitude: json["latitude"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        image: List<HallImage>.from(
            json["image"].map((x) => HallImage.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "phone": phone,
        "desc": desc,
        "longitude": longitude,
        "latitude": latitude,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "image": List<dynamic>.from(image.map((x) => x.toJson())),
      };
}

class HallImage {
  int id;
  String url;

  HallImage({
    required this.id,
    required this.url,
  });

  factory HallImage.fromJson(Map<String, dynamic> json) => HallImage(
        id: json["id"],
        url: json["url"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "url": url,
      };
}
