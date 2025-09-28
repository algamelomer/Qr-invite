class InitDataModel {
  int authMode;

  InitDataModel({
    required this.authMode,
  });

  factory InitDataModel.fromJson(Map<String, dynamic> json) => InitDataModel(
        authMode: json["auth_type"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "auth_type": authMode,
      };
}
