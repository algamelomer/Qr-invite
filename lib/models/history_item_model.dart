// To parse this JSON data, do
//
//     final historyItem = historyItemFromJson(jsonString);

import 'dart:convert';

HistoryItem historyItemFromJson(String str) => HistoryItem.fromJson(json.decode(str));

String historyItemToJson(HistoryItem data) => json.encode(data.toJson());

class HistoryItem {
  int id;
  String value;
  int type;
  int userId;
  DateTime createdAt;
  DateTime updatedAt;

  HistoryItem({
    required this.id,
    required this.value,
    required this.type,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    id: json["id"],
    value: json["value"],
    type: json["type"],
    userId: json["user_id"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "value": value,
    "type": type,
    "user_id": userId,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
