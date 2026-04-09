class TipReportModel {
  final String id;
  final String staffId;
  final String staffNickname;
  final String imageUrl;      // PayPay受け取り履歴スクリーンショット
  final double amount;        // 申請金額
  final String status;        // pending / approved / rejected
  final DateTime submittedAt;
  final DateTime? processedAt;
  final String? adminNote;

  TipReportModel({
    required this.id,
    required this.staffId,
    required this.staffNickname,
    required this.imageUrl,
    required this.amount,
    this.status = 'pending',
    required this.submittedAt,
    this.processedAt,
    this.adminNote,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staffId': staffId,
      'staffNickname': staffNickname,
      'imageUrl': imageUrl,
      'amount': amount,
      'status': status,
      'submittedAt': submittedAt.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'adminNote': adminNote,
    };
  }

  factory TipReportModel.fromMap(Map<String, dynamic> map) {
    return TipReportModel(
      id: map['id'] as String? ?? '',
      staffId: map['staffId'] as String? ?? '',
      staffNickname: map['staffNickname'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] as String? ?? 'pending',
      submittedAt: DateTime.parse(
        map['submittedAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      processedAt: map['processedAt'] != null
          ? DateTime.parse(map['processedAt'] as String)
          : null,
      adminNote: map['adminNote'] as String?,
    );
  }
}
