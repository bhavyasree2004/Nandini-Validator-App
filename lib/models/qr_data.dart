class QRData {
  final String id;
  final String? alternateId;
  final String manufacturer;
  final String manufacturingDate;
  final String expiryDate;
  final String facility;
  final DateTime createdAt;
  final int scanCount;
  final bool isScanned;

  QRData({
    required this.id,
    this.alternateId,
    required this.manufacturer,
    required this.manufacturingDate,
    required this.expiryDate,
    required this.facility,
    required this.createdAt,
    required this.scanCount,
    required this.isScanned,
  });

  factory QRData.fromJson(Map<String, dynamic> json) {
    return QRData(
      id: json['id'],
      alternateId: json['alternateId'],
      manufacturer: json['manufacturer'],
      manufacturingDate: json['manufacturingDate'],
      expiryDate: json['expiryDate'],
      facility: json['facility'],
      createdAt: DateTime.parse(json['createdAt']),
      scanCount: json['scanCount'] ?? 0,
      isScanned: json['isScanned'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'alternateId': alternateId,
      'manufacturer': manufacturer,
      'manufacturingDate': manufacturingDate,
      'expiryDate': expiryDate,
      'facility': facility,
      'createdAt': createdAt.toIso8601String(),
      'scanCount': scanCount,
      'isScanned': isScanned,
    };
  }
}