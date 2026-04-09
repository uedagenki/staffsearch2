import 'package:latlong2/latlong.dart';

enum ShopStatus { active, inactive, pending }

class ShopModel {
  final String id;
  final String name;           // 店舗名
  final String description;   // 店舗説明
  final String address;        // 住所・エリア
  final double latitude;
  final double longitude;
  final String? shopImageUrl;  // 店舗写真URL
  final String? shopImagePath; // 店舗写真ローカルパス
  final String? qrCodeUrl;     // PayPay QRコードURL
  final String? qrCodeImagePath;
  final String category;       // 業種カテゴリ
  final ShopStatus status;
  final DateTime registeredAt;
  final String shopCode;       // 店舗管理コード
  final String? contactInfo;   // 問い合わせ情報（任意）
  final List<String> staffIds; // 紐付くスタッフIDリスト

  ShopModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.shopImageUrl,
    this.shopImagePath,
    this.qrCodeUrl,
    this.qrCodeImagePath,
    required this.category,
    this.status = ShopStatus.active,
    required this.registeredAt,
    required this.shopCode,
    this.contactInfo,
    this.staffIds = const [],
  });

  LatLng get latLng => LatLng(latitude, longitude);

  ShopModel copyWith({
    String? name,
    String? description,
    String? address,
    double? latitude,
    double? longitude,
    String? shopImageUrl,
    String? shopImagePath,
    String? qrCodeUrl,
    String? qrCodeImagePath,
    String? category,
    ShopStatus? status,
    String? contactInfo,
    List<String>? staffIds,
  }) {
    return ShopModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      shopImageUrl: shopImageUrl ?? this.shopImageUrl,
      shopImagePath: shopImagePath ?? this.shopImagePath,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      qrCodeImagePath: qrCodeImagePath ?? this.qrCodeImagePath,
      category: category ?? this.category,
      status: status ?? this.status,
      registeredAt: registeredAt,
      shopCode: shopCode,
      contactInfo: contactInfo ?? this.contactInfo,
      staffIds: staffIds ?? this.staffIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'shopImageUrl': shopImageUrl,
      'shopImagePath': shopImagePath,
      'qrCodeUrl': qrCodeUrl,
      'qrCodeImagePath': qrCodeImagePath,
      'category': category,
      'status': status.index,
      'registeredAt': registeredAt.toIso8601String(),
      'shopCode': shopCode,
      'contactInfo': contactInfo,
      'staffIds': staffIds,
    };
  }

  factory ShopModel.fromMap(Map<String, dynamic> map) {
    return ShopModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      address: map['address'] ?? '',
      latitude: (map['latitude'] ?? 35.6762).toDouble(),
      longitude: (map['longitude'] ?? 139.6503).toDouble(),
      shopImageUrl: map['shopImageUrl'],
      shopImagePath: map['shopImagePath'],
      qrCodeUrl: map['qrCodeUrl'],
      qrCodeImagePath: map['qrCodeImagePath'],
      category: map['category'] ?? 'その他',
      status: ShopStatus.values[map['status'] ?? 0],
      registeredAt: DateTime.parse(
          map['registeredAt'] ?? DateTime.now().toIso8601String()),
      shopCode: map['shopCode'] ?? '',
      contactInfo: map['contactInfo'],
      staffIds: List<String>.from(map['staffIds'] ?? []),
    );
  }
}
