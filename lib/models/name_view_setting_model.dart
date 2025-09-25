class NameViewSettings {
  NameViewSettings({
    required this.fontFamily,
    required this.fontSize,
    required this.colorHex,
    required this.x, // 0.0 → left   1.0 → right
    required this.y, // 0.0 → top    1.0 → bottom   x → 0.5 and y → 0.5 → exact centre
    required this.imageWidth,
    required this.imageHeight,
  });

  String fontFamily;
  int fontSize;
  String colorHex; // e.g. "#007BFF"
  double x;
  double y;
  double imageWidth;
  double imageHeight;
}
