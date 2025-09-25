// To parse this JSON data, do
//
//     final paymentResponse = paymentResponseFromJson(jsonString);

import 'dart:convert';

import 'package:invite_app/models/user_invitation_model.dart';

PaymentResponse paymentResponseFromJson(String str) =>
    PaymentResponse.fromJson(json.decode(str));

String paymentResponseToJson(PaymentResponse data) =>
    json.encode(data.toJson());

class PaymentResponse {
  bool success;
  UserInvitation userInvitation;
  String? cartId;
  // String? data;

  PaymentResponse({
    required this.success,
    required this.userInvitation,
    required this.cartId,
    // required this.data,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) =>
      PaymentResponse(
        success: json["success"],
        userInvitation: UserInvitation.fromJson(json["user_invitation"]),
        cartId: json["cart_id"],
        // data: json["data"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "user_invitation": userInvitation.toJson(),
        "cart_id": cartId,
        // "data": data,
      };
}
