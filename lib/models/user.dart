import 'dart:convert';

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());

class User {
  int id;
  String? name;
  String? email;
  String? phone;
  DateTime? emailVerifiedAt;
  DateTime? userVerified;
  String? url;
  String? code;
  dynamic wallet;
  dynamic referralId;
  int? otp;
  DateTime? createdAt;
  DateTime? updatedAt;
  String token;
  num? referralCount;
  num? referralCountNotActive;
  num? userHasPayment;
  num? sumReferralPayment;
  String? bankName;
  String? iban;
  String? subscription;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.emailVerifiedAt,
    this.userVerified,
    this.url,
    this.code,
    this.wallet,
    this.referralId,
    required this.otp,
    this.createdAt,
    this.updatedAt,
    required this.token,
    this.referralCount,
    this.referralCountNotActive,
    this.userHasPayment,
    this.sumReferralPayment,
    this.iban,
    this.bankName,
    this.subscription,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        name: json["name"],
        email: json["email"],
        phone: json["phone"],
        url: json["url"],
        code: json["code"],
        emailVerifiedAt: json["email_verified_at"] == null
            ? null
            : DateTime.parse(json["email_verified_at"]),
        userVerified: json["user_verified"] == null
            ? null
            : DateTime.parse(json["user_verified"]),
        otp: json["otp"],
        wallet: json["wallet"],
        referralId: json["referral_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        token: json["token"] ?? '',
        referralCount: json["referral_count"],
        referralCountNotActive: json["referral_count_not_active"],
        userHasPayment: json["user_has_payment"],
        sumReferralPayment: json["sum_referral_payment"],
        iban: json["iban"],
        bankName: json["bank_name"],
        subscription: json["subscription"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "phone": phone,
        "email_verified_at": emailVerifiedAt?.toIso8601String(),
        "user_verified": userVerified?.toIso8601String(),
        "otp": otp,
        "code": code,
        "url": url,
        "wallet": wallet,
        "referral_id": referralId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "token": token,
        "referral_count": referralCount,
        "referral_count_not_active": referralCountNotActive,
        "user_has_payment": userHasPayment,
        "sum_referral_payment": sumReferralPayment,
        "iban": iban,
        "bank_name": bankName,
        "subscription": subscription,
      };
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    DateTime? emailVerifiedAt,
    DateTime? userVerified,
    int? otp,
    String? url,
    String? code,
    dynamic wallet,
    dynamic referralId,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? token,
    num? referralCount,
    num? referralCountNotActive,
    num? userHasPayment,
    num? sumReferralPayment,
    String? bankName,
    String? iban,
    String? subscription,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      token: token ?? this.token,
      otp: otp ?? this.otp,
      url: url ?? this.url,
      code: url ?? this.code,
      referralId: url ?? this.referralId,
      wallet: url ?? this.wallet,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      userVerified: userVerified ?? this.userVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      referralCount: referralCount ?? this.referralCount,
      referralCountNotActive:
          referralCountNotActive ?? this.referralCountNotActive,
      userHasPayment: userHasPayment ?? this.userHasPayment,
      sumReferralPayment: sumReferralPayment ?? this.sumReferralPayment,
      bankName: bankName ?? this.bankName,
      iban: iban ?? this.iban,
      subscription: subscription ?? this.subscription,
    );
  }
}
