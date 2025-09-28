// To parse this JSON data, do
//
//     final userInvitation = userInvitationFromJson(jsonString);

import 'dart:convert';

import 'invitation_item_model.dart';

List<UserInvitation> userInvitationFromJson(String str) =>
    List<UserInvitation>.from(
        json.decode(str).map((x) => UserInvitation.fromJson(x)));

String userInvitationToJson(List<UserInvitation> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UserInvitation {
  int id;
  String? name;
  String? invitationDate;
  String? invitationTime;
  String state;
  String numberInvitees;
  String? attendanceNumber;
  String? invitationType;

  // List<Image>? image;
  String invitationImage;
  List<InvitedUser>? invitedUsers;
  InvitationItemModel? invitation;
  List<PaymentUserUnvitation>? paymentUserUnvitations;
  TextSetting? textSetting;

  UserInvitation({
    required this.id,
    required this.state,
    required this.name,
    required this.invitationDate,
    required this.invitationTime,
    required this.numberInvitees,
    required this.attendanceNumber,
    required this.invitationType,
    // required this.image,
    required this.invitationImage,
    required this.invitedUsers,
    required this.invitation,
    required this.paymentUserUnvitations,
    this.textSetting,
  });

  factory UserInvitation.fromJson(Map<String, dynamic> json) => UserInvitation(
        id: json["id"],
        state: json["state"].toString(),
        name: json["name"],
        invitationDate: json["invitation_date"],
        invitationTime: json["invitation_time"],
        numberInvitees: json["number_invitees"].toString(),
        attendanceNumber: json["attendance_number"].toString(),
        invitationImage: json["image_user_invitation"].toString(),
        invitationType: json["invitation_type"]?.toString() ?? "standard",

        // image: json["image"] == null
        //     ? null
        //     : List<Image>.from(json["image"].map((x) => Image.fromJson(x))),
        invitedUsers: json["invitedUsers"] == null
            ? null
            : List<InvitedUser>.from(
                json["invitedUsers"].map((x) => InvitedUser.fromJson(x))),
        invitation: json["invitation"] == null
            ? null
            : InvitationItemModel.fromJson(json["invitation"]),
        paymentUserUnvitations: json["payment_user_unvitations"] == null
            ? null
            : List<PaymentUserUnvitation>.from(json["payment_user_unvitations"]
                .map((x) => PaymentUserUnvitation.fromJson(x))),

        textSetting:
            json["text"] == null ? null : TextSetting.fromJson(json["text"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "state": state,
        "name": name,
        "number_invitees": numberInvitees,
        "attendance_number": attendanceNumber,
        "image_user_invitation": invitationImage,
        "invitation_type": invitationType,
        // "image": image == null
        //     ? null
        //     : List<dynamic>.from(image!.map((x) => x.toJson())),
        "invitedUsers": invitedUsers == null
            ? null
            : List<dynamic>.from(invitedUsers!.map((x) => x.toJson())),
        "invitation": invitation?.toJson(),
        "payment_user_unvitations": paymentUserUnvitations == null
            ? null
            : List<dynamic>.from(
                paymentUserUnvitations!.map((x) => x.toJson())),
        "text": textSetting?.toJson(),
      };
}

class Image {
  int id;
  String url;

  Image({
    required this.id,
    required this.url,
  });

  factory Image.fromJson(Map<String, dynamic> json) => Image(
        id: json["id"],
        url: json["url"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "url": url,
      };
}

class InvitedUser {
  int id;
  String name;
  String phone;
  String code;
  String qr;
  String? note;
  int userInvitationsId;
  String statusEn;
  String statusAr;
  String statusDescribtionAr;
  String statusDescribtionEn;
  String statusColor;
  DateTime createdAt;
  DateTime updatedAt;

  InvitedUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.code,
    required this.qr,
    required this.note,
    required this.userInvitationsId,
    required this.statusEn,
    required this.statusAr,
    required this.statusDescribtionAr,
    required this.statusDescribtionEn,
    required this.statusColor,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InvitedUser.fromJson(Map<String, dynamic> json) => InvitedUser(
        id: json["id"],
        name: json["name"],
        phone: json["phone"],
        code: json["code"],
        qr: json["qr"],
        note: json["note"],
        userInvitationsId: json["user_invitations_id"],
        statusEn: json["status"],
        statusAr: json["status_ar"],
        statusDescribtionAr: json["description_ar"],
        statusDescribtionEn: json["description_en"],
        statusColor: json["color"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "phone": phone,
        "code": code,
        "qr": qr,
        "user_invitations_id": userInvitationsId,
        "status": statusEn,
        "status_ar": statusAr,
        "description_ar": statusDescribtionAr,
        "description_en": statusDescribtionEn,
        "color": statusColor,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

class PaymentUserUnvitation {
  int id;
  dynamic idPayment;
  int status;
  int value;
  int userInvitationId;
  DateTime createdAt;
  DateTime updatedAt;

  PaymentUserUnvitation({
    required this.id,
    required this.idPayment,
    required this.status,
    required this.value,
    required this.userInvitationId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentUserUnvitation.fromJson(Map<String, dynamic> json) =>
      PaymentUserUnvitation(
        id: json["id"],
        idPayment: json["id_payment"],
        status: json["status"],
        value: json["value"],
        userInvitationId: json["user_invitation_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "id_payment": idPayment,
        "status": status,
        "value": value,
        "user_invitation_id": userInvitationId,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}

class TextSetting {
  String textColor;
  String fontSize;
  String fontType;
  String textX;
  String textY;
  String? imageWidth;
  String? imageHeight;

  TextSetting({
    required this.textColor,
    required this.fontSize,
    required this.fontType,
    required this.textX,
    required this.textY,
    this.imageWidth,
    this.imageHeight,
  });

  factory TextSetting.fromJson(Map<String, dynamic> json) => TextSetting(
        textColor: json["color"],
        fontSize: json["size"],
        fontType: json["font"],
        textX: json["x"],
        textY: json["y"],
        imageWidth: json["width"] ?? '0',
        imageHeight: json["height"] ?? '0',
      );

  Map<String, dynamic> toJson() => {
        "color": textColor,
        "size": fontSize,
        "font": fontType,
        "x": textX,
        "y": textY,
        "width": imageWidth,
        "height": imageHeight,
      };
}
