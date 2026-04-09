import 'package:latlong2/latlong.dart';

enum StaffStatus { active, inactive, pending }

class StaffModel {
  final String id;
  final String nickname; // 表示名（匿名ニックネーム）
  final String workLocation; // 勤務場所の説明
  final double latitude;
  final double longitude;
  final String? faceImagePath; // 顔写真のローカルパス
  final String? faceImageUrl;  // 顔写真のネットワークURL
  final String? qrCodeImagePath; // PayPay QRコードのパス
  final String? qrCodeUrl; // QRコードURL（オプション）
  final String jobCategory; // 職種カテゴリ
  final String gender; // 性別（男性/女性/その他）
  final StaffStatus status;
  final DateTime registeredAt;
  final int totalTips; // 累計チップ受取金額（ポイント）
  final String staffCode; // スタッフ管理コード

  // ── 認証情報 ──
  final String? email;        // メールアドレス（任意）
  final String? passwordHash; // パスワードハッシュ（任意）

  // ── 店舗情報（必須） ──
  final String shopName;        // 店舗名（必須）
  final String shopAddress;     // 店舗住所（必須）
  final String shopCategory;    // 業種カテゴリ（必須）
  final String? shopDescription; // 店舗説明（任意）
  final String? shopImageUrl;    // 店舗写真URL（任意）
  final String? shopContact;     // 問い合わせ情報（任意）

  StaffModel({
    required this.id,
    required this.nickname,
    required this.workLocation,
    required this.latitude,
    required this.longitude,
    this.faceImagePath,
    this.faceImageUrl,
    this.qrCodeImagePath,
    this.qrCodeUrl,
    required this.jobCategory,
    this.gender = 'その他',
    this.status = StaffStatus.active,
    required this.registeredAt,
    this.totalTips = 0,
    required this.staffCode,
    // 認証情報
    this.email,
    this.passwordHash,
    // 店舗情報（必須）
    required this.shopName,
    required this.shopAddress,
    required this.shopCategory,
    this.shopDescription,
    this.shopImageUrl,
    this.shopContact,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  StaffModel copyWith({
    String? nickname,
    String? workLocation,
    double? latitude,
    double? longitude,
    String? faceImagePath,
    String? faceImageUrl,
    String? qrCodeImagePath,
    String? qrCodeUrl,
    String? jobCategory,
    String? gender,
    StaffStatus? status,
    int? totalTips,
    String? shopName,
    String? shopAddress,
    String? shopDescription,
    String? shopImageUrl,
    String? shopCategory,
    String? shopContact,
  }) {
    return StaffModel(
      id: id,
      nickname: nickname ?? this.nickname,
      workLocation: workLocation ?? this.workLocation,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      faceImagePath: faceImagePath ?? this.faceImagePath,
      faceImageUrl: faceImageUrl ?? this.faceImageUrl,
      qrCodeImagePath: qrCodeImagePath ?? this.qrCodeImagePath,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      jobCategory: jobCategory ?? this.jobCategory,
      gender: gender ?? this.gender,
      status: status ?? this.status,
      registeredAt: registeredAt,
      totalTips: totalTips ?? this.totalTips,
      staffCode: staffCode,
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      shopDescription: shopDescription ?? this.shopDescription,
      shopImageUrl: shopImageUrl ?? this.shopImageUrl,
      shopCategory: shopCategory ?? this.shopCategory,
      shopContact: shopContact ?? this.shopContact,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nickname': nickname,
      'workLocation': workLocation,
      'latitude': latitude,
      'longitude': longitude,
      'faceImagePath': faceImagePath,
      'faceImageUrl': faceImageUrl,
      'qrCodeImagePath': qrCodeImagePath,
      'qrCodeUrl': qrCodeUrl,
      'jobCategory': jobCategory,
      'gender': gender,
      'status': status.index,
      'registeredAt': registeredAt.toIso8601String(),
      'totalTips': totalTips,
      'staffCode': staffCode,
      'email': email,
      'passwordHash': passwordHash,
      'shopName': shopName,
      'shopAddress': shopAddress,
      'shopDescription': shopDescription,
      'shopImageUrl': shopImageUrl,
      'shopCategory': shopCategory,
      'shopContact': shopContact,
    };
  }

  factory StaffModel.fromMap(Map<String, dynamic> map) {
    return StaffModel(
      id: map['id'] ?? '',
      nickname: map['nickname'] ?? '',
      workLocation: map['workLocation'] ?? '',
      latitude: (map['latitude'] ?? 35.6762).toDouble(),
      longitude: (map['longitude'] ?? 139.6503).toDouble(),
      faceImagePath: map['faceImagePath'],
      faceImageUrl: map['faceImageUrl'],
      qrCodeImagePath: map['qrCodeImagePath'],
      qrCodeUrl: map['qrCodeUrl'],
      jobCategory: map['jobCategory'] ?? 'その他',
      gender: map['gender'] ?? 'その他',
      status: StaffStatus.values[map['status'] ?? 0],
      registeredAt: DateTime.parse(
          map['registeredAt'] ?? DateTime.now().toIso8601String()),
      totalTips: map['totalTips'] ?? 0,
      staffCode: map['staffCode'] ?? '',
      email: map['email'],
      passwordHash: map['passwordHash'],
      shopName: map['shopName'] ?? '',
      shopAddress: map['shopAddress'] ?? '',
      shopCategory: map['shopCategory'] ?? 'その他',
      shopDescription: map['shopDescription'],
      shopImageUrl: map['shopImageUrl'],
      shopContact: map['shopContact'],
    );
  }
}

// チップ受取履歴
class TipHistory {
  final String id;
  final String staffId;
  final int amount;
  final DateTime receivedAt;
  final String? receiptImagePath; // 受取履歴画像
  final bool isConfirmed; // 運営確認済み

  TipHistory({
    required this.id,
    required this.staffId,
    required this.amount,
    required this.receivedAt,
    this.receiptImagePath,
    this.isConfirmed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staffId': staffId,
      'amount': amount,
      'receivedAt': receivedAt.toIso8601String(),
      'receiptImagePath': receiptImagePath,
      'isConfirmed': isConfirmed,
    };
  }

  factory TipHistory.fromMap(Map<String, dynamic> map) {
    return TipHistory(
      id: map['id'] ?? '',
      staffId: map['staffId'] ?? '',
      amount: map['amount'] ?? 0,
      receivedAt: DateTime.parse(
          map['receivedAt'] ?? DateTime.now().toIso8601String()),
      receiptImagePath: map['receiptImagePath'],
      isConfirmed: map['isConfirmed'] ?? false,
    );
  }
}
