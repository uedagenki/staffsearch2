import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';
import 'staff_register_screen.dart';
import 'staff_profile_edit_screen.dart';


class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StaffProvider>(
      builder: (context, provider, _) {
        if (!provider.isStaffLoggedIn) {
          return _buildNotLoggedIn(context);
        }
        final staff = provider.currentStaff!;
        final histories = provider.getStaffTipHistories(staff.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('マイページ'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: AppTheme.primaryPurple),
                tooltip: 'プロフィール編集',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StaffProfileEditScreen(staff: staff),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: AppTheme.textSecondary),
                onPressed: () {
                  provider.staffLogout();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ログアウトしました'),
                      backgroundColor: AppTheme.surfaceCard,
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // プロフィールカード
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            staff.nickname.isNotEmpty
                                ? staff.nickname[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              staff.nickname,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              staff.jobCategory,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.badge,
                                    color: Colors.white70, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  staff.staffCode,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ステータス
                _buildStatusBadge(staff.status),

                const SizedBox(height: 20),

                // 累計チップ
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.warningAmber.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.monetization_on,
                              color: AppTheme.warningAmber, size: 20),
                          SizedBox(width: 8),
                          Text(
                            '累計チップ受取金額',
                            style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '¥${staff.totalTips.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                        style: const TextStyle(
                          color: AppTheme.warningAmber,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${histories.length}件の受取',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // PayPay受取履歴送付セクション
                const Text(
                  '受取履歴の送付',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PayPayでチップを受け取ったら、受取履歴のスクリーンショットを運営に送ってください。',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _showSubmitReceiptDialog(context, provider, staff.id),
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('受取履歴を送付する'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.teal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 受取履歴リスト
                if (histories.isNotEmpty) ...[
                  const Text(
                    '受取履歴',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...histories.take(10).map((h) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.warningAmber
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.payments,
                                  color: AppTheme.warningAmber, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${h.receivedAt.year}/${h.receivedAt.month}/${h.receivedAt.day}',
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12),
                                  ),
                                  Text(
                                    h.isConfirmed ? '確認済み' : '確認待ち',
                                    style: TextStyle(
                                      color: h.isConfirmed
                                          ? AppTheme.successGreen
                                          : AppTheme.warningAmber,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '¥${h.amount}',
                              style: const TextStyle(
                                color: AppTheme.warningAmber,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(StaffStatus status) {
    Color color = AppTheme.textSecondary;
    String text = '非表示中';
    IconData icon = Icons.visibility_off;

    switch (status) {
      case StaffStatus.active:
        color = AppTheme.successGreen;
        text = '地図に表示中';
        icon = Icons.visibility;
        break;
      case StaffStatus.pending:
        color = AppTheme.warningAmber;
        text = '審査待ち';
        icon = Icons.hourglass_top;
        break;
      case StaffStatus.inactive:
        color = AppTheme.textSecondary;
        text = '非表示中';
        icon = Icons.visibility_off;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            'ステータス: $text',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _showSubmitReceiptDialog(
      BuildContext context, StaffProvider provider, String staffId) {
    showDialog(
      context: context,
      builder: (_) => _ReceiptSubmitDialog(provider: provider, staffId: staffId),
    );
  }

  Widget _buildNotLoggedIn(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('マイページ')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 24),
              const Text(
                'スタッフ専用',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'スタッフ・店舗の登録・ログインはこちら',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const StaffRegisterScreen()),
                    );
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text('スタッフ・店舗 登録 / ログイン'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'ユーザーはアプリ登録不要で\nスタッフ・店舗を検索できます',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptSubmitDialog extends StatefulWidget {
  final StaffProvider provider;
  final String staffId;

  const _ReceiptSubmitDialog({
    required this.provider,
    required this.staffId,
  });

  @override
  State<_ReceiptSubmitDialog> createState() => _ReceiptSubmitDialogState();
}

class _ReceiptSubmitDialogState extends State<_ReceiptSubmitDialog> {
  final amountController = TextEditingController();
  String? _receiptImageBase64;
  bool _isUploading = false;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> _pickReceiptImage() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Web版では画像選択機能は利用できません'),
          backgroundColor: AppTheme.warningAmber,
        ),
      );
      return;
    }

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        
        // 画像をBase64エンコード
        final base64Image = 'data:image/${image.path.split('.').last};base64,${base64Encode(bytes)}';
        
        setState(() {
          _receiptImageBase64 = base64Image;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('画像を選択しました'),
              backgroundColor: AppTheme.successGreen,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('画像選択エラー: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('画像選択エラー: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitReceipt() async {
    final amount = int.tryParse(amountController.text) ?? 0;
    
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('金額を入力してください'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_receiptImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('受取履歴のスクリーンショットを選択してください'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      await widget.provider.addTipHistory(
        staffId: widget.staffId,
        amount: amount,
        receiptImageBase64: _receiptImageBase64,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('受取履歴を送付しました。運営の確認をお待ちください'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('送付エラー: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surfaceCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        '受取履歴を送付',
        style: TextStyle(color: AppTheme.textPrimary),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '受け取った金額を入力してください',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20),
              decoration: const InputDecoration(
                labelText: '金額（円）',
                prefixText: '¥',
                prefixStyle: TextStyle(color: AppTheme.warningAmber),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'PayPay受取履歴のスクリーンショット',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            
            // 画像選択ボタン
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isUploading ? null : _pickReceiptImage,
                icon: Icon(
                  _receiptImageBase64 != null ? Icons.check_circle : Icons.add_photo_alternate,
                  color: _receiptImageBase64 != null ? AppTheme.successGreen : AppTheme.teal,
                ),
                label: Text(
                  _receiptImageBase64 != null ? '画像が選択されました' : '画像を選択',
                  style: TextStyle(
                    color: _receiptImageBase64 != null ? AppTheme.successGreen : AppTheme.teal,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: _receiptImageBase64 != null ? AppTheme.successGreen : AppTheme.teal,
                  ),
                ),
              ),
            ),
            
            // プレビュー
            if (_receiptImageBase64 != null) ...[
              const SizedBox(height: 12),
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successGreen),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(_receiptImageBase64!.split(',')[1]),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 12),
            const Text(
              '※ 運営がPayPayの受取履歴を確認後、金額が反映されます',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.pop(context),
          child: const Text(
            'キャンセル',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _isUploading ? null : _submitReceipt,
          child: _isUploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('送付する'),
        ),
      ],
    );
  }
}
