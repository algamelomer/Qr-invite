import 'package:invite_app/models/invitation_item_model.dart';
import 'dart:convert';

class UserPrivateInvitationModel {
  int id;
  InvitationItemModel invitation;
  Expiration expiration;
  String? paymentUuid;

  UserPrivateInvitationModel({
    required this.id,
    required this.invitation,
    required this.expiration,
    required this.paymentUuid,
  });

  factory UserPrivateInvitationModel.fromRawJson(String str) =>
      UserPrivateInvitationModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserPrivateInvitationModel.fromJson(Map<String, dynamic> json) =>
      UserPrivateInvitationModel(
        id: json["id"],
        invitation: InvitationItemModel.fromJson(json["invitation"]),
        expiration: Expiration.fromJson(json["expiration"]),
        paymentUuid: json["payment_uuid"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "invitation": invitation.toJson(),
        "expiration": expiration.toJson(),
        "payment_uuid": paymentUuid,
      };
}

class Expiration {
  String message;
  DateTime expireDate;
  bool status;

  Expiration({
    required this.message,
    required this.expireDate,
    required this.status,
  });

  factory Expiration.fromRawJson(String str) =>
      Expiration.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Expiration.fromJson(Map<String, dynamic> json) => Expiration(
        message: json["message"],
        expireDate:
            DateTime.tryParse(json["expire_date"] ?? '') ?? DateTime.now(),
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
      };
}
