class CarModel {
  final String id;
  final String customerName;
  final String phone;
  final String plateNumber;
  final String carType;
  final String color;
  final String service;
  final String status;
  final DateTime createdAt;

  CarModel({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.plateNumber,
    required this.carType,
    required this.color,
    required this.service,
    required this.status,
    required this.createdAt,
  });

  factory CarModel.fromMap(String id, Map<String, dynamic> data) {
    return CarModel(
      id: id,
      customerName: data['customerName'] ?? '',
      phone: data['phone'] ?? '',
      plateNumber: data['plateNumber'] ?? '',
      carType: data['carType'] ?? '',
      color: data['color'] ?? '',
      service: data['service'] ?? '',
      status: data['status'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'phone': phone,
      'plateNumber': plateNumber,
      'carType': carType,
      'color': color,
      'service': service,
      'status': status,
      'createdAt': createdAt,
    };
  }
}