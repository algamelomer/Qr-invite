class ContactModel {
  final String id;
  final String? name;
  final String mobileNumber;
  String? note;
  ContactModel({
    required this.id,
    this.name,
    required this.mobileNumber,
    this.note,
  });
}
