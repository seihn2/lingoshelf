import 'dart:convert';

class BookStyle {
  double fontSize;
  String fontFamily;
  double fontWeight;
  double lineHeight;
  double letterSpacing;
  double wordSpacing;
  double paragraphSpacing;
  double sideMargin;
  double topMargin;
  double bottomMargin;
  double indent;
  int maxColumnCount;
  double headingFontSize;
  double columnThreshold;
  // Preserve manual breakpoints. Auto keeps enough space for two legible
  // columns, including on tablets with enlarged reading type.
  bool adaptiveColumns;
  double get effectiveThreshold => adaptiveColumns && maxColumnCount == 0
      ? ((fontSize * 16 * 40 + 2 * sideMargin) / 20).ceil().clamp(40, 60) * 20.0
      : columnThreshold;

  BookStyle({
    this.fontSize = 1.4,
    this.fontFamily = 'Arial',
    this.fontWeight = 400,
    this.lineHeight = 1.65,
    this.letterSpacing = 0.0,
    this.wordSpacing = 0.0,
    this.paragraphSpacing = 1.0,
    this.sideMargin = 8.0,
    this.topMargin = 60.0,
    this.bottomMargin = 50.0,
    this.indent = 0,
    this.maxColumnCount = 0,
    this.headingFontSize = 1.0,
    this.columnThreshold = 720.0,
    bool? adaptiveColumns,
  }) : adaptiveColumns = adaptiveColumns ?? (columnThreshold == 720);

  BookStyle copyWith({
    double? fontSize,
    String? fontFamily,
    double? fontWeight,
    double? lineHeight,
    double? letterSpacing,
    double? wordSpacing,
    double? paragraphSpacing,
    double? sideMargin,
    double? topMargin,
    double? bottomMargin,
    double? indent,
    int? maxColumnCount,
    double? headingFontSize,
    double? columnThreshold,
    bool? adaptiveColumns,
  }) {
    return BookStyle(
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      fontWeight: fontWeight ?? this.fontWeight,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      wordSpacing: wordSpacing ?? this.wordSpacing,
      paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
      sideMargin: sideMargin ?? this.sideMargin,
      topMargin: topMargin ?? this.topMargin,
      bottomMargin: bottomMargin ?? this.bottomMargin,
      indent: indent ?? this.indent,
      maxColumnCount: maxColumnCount ?? this.maxColumnCount,
      headingFontSize: headingFontSize ?? this.headingFontSize,
      columnThreshold: columnThreshold ?? this.columnThreshold,
      adaptiveColumns:
          adaptiveColumns ?? (columnThreshold == null && this.adaptiveColumns),
    );
  }

  Map<String, Object> toMap() {
    return {
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'fontWeight': fontWeight,
      'lineHeight': lineHeight,
      'letterSpacing': letterSpacing,
      'wordSpacing': wordSpacing,
      'paragraphSpacing': paragraphSpacing,
      'sideMargin': sideMargin,
      'topMargin': topMargin,
      'bottomMargin': bottomMargin,
      'indent': indent,
      'maxColumnCount': maxColumnCount,
      'headingFontSize': headingFontSize,
      'columnThreshold': columnThreshold,
      'adaptiveColumns': adaptiveColumns,
    };
  }

  String toJson() {
    return '''
    {
      "fontSize": $fontSize,
      "fontFamily": "$fontFamily",
      "fontWeight": $fontWeight,
      "lineHeight": $lineHeight,
      "letterSpacing": $letterSpacing,
      "wordSpacing": $wordSpacing,
      "paragraphSpacing": $paragraphSpacing,
      "sideMargin": $sideMargin,
      "topMargin": $topMargin,
      "bottomMargin": $bottomMargin,
      "indent": $indent,
      "maxColumnCount": $maxColumnCount,
      "headingFontSize": $headingFontSize,
      "adaptiveColumns": $adaptiveColumns,
      "columnThreshold": $columnThreshold
    }
    ''';
  }

  factory BookStyle.fromJson(String json) {
    Map<String, dynamic> data = jsonDecode(json);
    double fontsSize = data['fontSize'] is String
        ? double.parse(data['fontSize'])
        : data['fontSize'];
    double paragraphSpacing = data['paragraphSpacing'] is String
        ? double.parse(data['paragraphSpacing'])
        : data['paragraphSpacing'];
    double fontWeight = data['fontWeight'] == null
        ? 400
        : data['fontWeight'] is String
            ? double.parse(data['fontWeight'])
            : data['fontWeight'];

    if (fontsSize > 3 || fontsSize < 0.5) {
      fontsSize = 1.4;
    }
    if (paragraphSpacing > 3 || paragraphSpacing < 0) {
      paragraphSpacing = 1.5;
    }

    return BookStyle(
      fontSize: fontsSize,
      fontFamily: data['fontFamily'],
      fontWeight: fontWeight,
      lineHeight: data['lineHeight'] is String
          ? double.parse(data['lineHeight'])
          : data['lineHeight'],
      letterSpacing: data['letterSpacing'] is String
          ? double.parse(data['letterSpacing'])
          : data['letterSpacing'],
      wordSpacing: data['wordSpacing'] is String
          ? double.parse(data['wordSpacing'])
          : data['wordSpacing'],
      paragraphSpacing: paragraphSpacing,
      sideMargin: data['sideMargin'] is String
          ? double.parse(data['sideMargin'])
          : data['sideMargin'],
      topMargin: data['topMargin'] is String
          ? double.parse(data['topMargin'])
          : data['topMargin'],
      bottomMargin: data['bottomMargin'] is String
          ? double.parse(data['bottomMargin'])
          : data['bottomMargin'],
      indent: data['indent'] == null
          ? 0
          : data['indent'] is String
              ? double.parse(data['indent'])
              : data['indent'],
      maxColumnCount: data['maxColumnCount'] == null
          ? 0
          : data['maxColumnCount'] is String
              ? int.parse(data['maxColumnCount'])
              : data['maxColumnCount'],
      headingFontSize: data['headingFontSize'] == null
          ? 1.5
          : data['headingFontSize'] is String
              ? double.parse(data['headingFontSize'])
              : data['headingFontSize'],
      columnThreshold:
          (double.tryParse(data['columnThreshold'].toString()) ?? 720.0)
              .clamp(400, 1200)
              .toDouble(),
      adaptiveColumns:
          data['adaptiveColumns'] is bool ? data['adaptiveColumns'] : null,
    );
  }
}
