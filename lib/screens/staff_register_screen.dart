import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';

class StaffRegisterScreen extends StatefulWidget {
  const StaffRegisterScreen({super.key});

  @override
  State<StaffRegisterScreen> createState() => _StaffRegisterScreenState();
}

class _StaffRegisterScreenState extends State<StaffRegisterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ── スタッフ登録フォーム ──
  final _staffFormKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _workLocationController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedStaffCategory = 'サービス業';
  String _selectedGender = 'その他';
  XFile? _faceImage;
  XFile? _qrCodeImage;

  // ── 店舗情報（必須） ──
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _shopDescController = TextEditingController();
  final _shopContactController = TextEditingController();
  String _selectedShopCategory = '飲食業';

  // ── ログインフォーム ──
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  bool _isLoading = false;

  // デフォルト座標（東京）
  static const double _lat = 35.6762;
  static const double _lng = 139.6503;

  final List<String> _staffCategories = [
    '飲食業',
    '美容師',
    'アパレル店員',
    'ディーラー',
    'スナック',
    'キャバクラ',
    'サービス業',
    '観光業',
    'エンターテインメント',
    'その他',
  ];
  final List<String> _shopCategories = [
    '飲食業',
    '美容・健康',
    'アパレル',
    'ディーラー',
    'スナック',
    'キャバクラ',
    'サービス業',
    'エンターテインメント',
    '観光業',
    'その他',
  ];
  final List<String> _genderOptions = [
    '男性',
    '女性',
    'その他',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nicknameController.dispose();
    _workLocationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _shopDescController.dispose();
    _shopContactController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  // ────────────────────────────────────────────
  // 画像選択
  // ────────────────────────────────────────────
  Future<void> _pickImage(bool isFace) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      if (picked != null) {
        setState(() {
          if (isFace) {
            _faceImage = picked;
          } else {
            _qrCodeImage = picked;
          }
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isFace ? '顔写真を選択しました' : 'QRコードを選択しました'),
              backgroundColor: AppTheme.successGreen,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('画像選択エラー: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ────────────────────────────────────────────
  // 画像をbase64エンコード
  // ────────────────────────────────────────────
  Future<String?> _encodeImageToBase64(XFile? imageFile) async {
    if (imageFile == null) return null;
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('画像エンコードエラー: $e');
      }
      return null;
    }
  }

  // ────────────────────────────────────────────
  // 住所から緯度経度を取得
  // ────────────────────────────────────────────
  Future<Map<String, double>> _getCoordinatesFromAddress(String address) async {
    try {
      // 住所に「日本」を追加して精度を向上
      final searchAddress = address.contains('日本') ? address : '日本 $address';
      final locations = await locationFromAddress(searchAddress);
      
      if (locations.isNotEmpty) {
        final location = locations.first;
        if (kDebugMode) {
          debugPrint('住所: $address → 緯度: ${location.latitude}, 経度: ${location.longitude}');
        }
        return {
          'latitude': location.latitude,
          'longitude': location.longitude,
        };
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('住所から座標取得エラー: $e');
      }
    }
    
    // 取得失敗時はデフォルト座標（東京）を返す
    return {'latitude': _lat, 'longitude': _lng};
  }

  // ────────────────────────────────────────────
  // スタッフ登録（店舗情報含む）
  // ────────────────────────────────────────────
  Future<void> _registerStaff() async {
    if (!_staffFormKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      // 住所から緯度経度を取得
      final coords = await _getCoordinatesFromAddress(
        _shopAddressController.text.trim(),
      );
      
      // 画像をbase64エンコード
      final faceImageBase64 = await _encodeImageToBase64(_faceImage);
      final qrCodeImageBase64 = await _encodeImageToBase64(_qrCodeImage);
      
      final provider = context.read<StaffProvider>();
      final code = await provider.registerStaff(
        nickname: _nicknameController.text.trim(),
        workLocation: _workLocationController.text.trim(),
        latitude: coords['latitude']!,
        longitude: coords['longitude']!,
        jobCategory: _selectedStaffCategory,
        gender: _selectedGender,
        faceImageUrl: faceImageBase64 != null ? 'data:image/jpeg;base64,$faceImageBase64' : null,
        qrCodeUrl: qrCodeImageBase64 != null ? 'data:image/jpeg;base64,$qrCodeImageBase64' : null,
        // 店舗情報（すべて必須）
        shopName: _shopNameController.text.trim(),
        shopAddress: _shopAddressController.text.trim(),
        shopCategory: _selectedShopCategory,
        shopDescription: _shopDescController.text.trim().isNotEmpty
            ? _shopDescController.text.trim()
            : null,
        shopContact: _shopContactController.text.trim().isNotEmpty
            ? _shopContactController.text.trim()
            : null,
      );
      if (mounted) _showComplete(code);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('登録エラー: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ────────────────────────────────────────────
  // ログイン（スタッフコード）
  // ────────────────────────────────────────────
  Future<void> _login() async {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text.trim();
    
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('メールアドレスとパスワードを入力してください'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    final success = await context.read<StaffProvider>().staffLoginWithEmail(email, password);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ログインしました'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('メールアドレスまたはパスワードが正しくありません'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ────────────────────────────────────────────
  // デモログイン
  // ────────────────────────────────────────────
  Future<void> _demoLogin() async {
    setState(() => _isLoading = true);
    // デモスタッフ (Hana) でログイン
    final success = await context.read<StaffProvider>().staffLogin('SS001');
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('デモスタッフ (Hana) でログインしました'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  // ────────────────────────────────────────────
  // 登録完了ダイアログ
  // ────────────────────────────────────────────
  void _showComplete(String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successGreen, size: 56),
            SizedBox(height: 8),
            Text(
              '登録完了！',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '地図にすぐ表示されます！\n以下のコードを保存してください。',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'スタッフコード',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'このコードでログインできます',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                // スタッフコードで自動ログイン
                final provider = context.read<StaffProvider>();
                await provider.staffLogin(code);
                
                if (mounted) {
                  Navigator.pop(context); // ダイアログ
                  Navigator.pop(context); // 登録画面
                  
                  // マイページに移動
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('登録完了！マイページでプロフィールを確認できます'),
                      backgroundColor: AppTheme.successGreen,
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPurple,
              ),
              child: const Text('マイページへ'),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────
  // build
  // ────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('スタッフ登録・ログイン'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.teal,
          labelColor: AppTheme.teal,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.person_add, size: 18), text: 'スタッフ登録'),
            Tab(icon: Icon(Icons.login, size: 18), text: 'ログイン'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStaffTab(),
          _buildLoginTab(),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════
  // タブ①：スタッフ登録（店舗情報含む）
  // ════════════════════════════════════════════
  Widget _buildStaffTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _staffFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ヘッダー
            _headerCard(
              icon: Icons.person_add,
              title: 'スタッフ登録',
              subtitle: '登録後すぐに地図に表示されます',
              color: AppTheme.primaryPurple,
            ),
            const SizedBox(height: 16),

            // プライバシー注意書き
            _infoBox(
              icon: Icons.shield,
              text: '個人名・連絡先は登録不要です。匿名ニックネームのみで活動できます。',
              color: AppTheme.warningAmber,
            ),
            const SizedBox(height: 24),

            // ═══════════ スタッフ基本情報 ═══════════
            _sectionTitle('スタッフ基本情報', Icons.person),
            const SizedBox(height: 16),

            // 表示名
            _label('表示名（ニックネーム）', required: true),
            TextFormField(
              controller: _nicknameController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '例: Hana, Riku, Mio',
                prefixIcon: Icon(Icons.person, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'ニックネームを入力してください' : null,
            ),
            const SizedBox(height: 16),

            // 勤務エリア
            _label('勤務エリア', required: true),
            TextFormField(
              controller: _workLocationController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '例: 渋谷区 道玄坂エリア',
                prefixIcon:
                    Icon(Icons.location_on, color: AppTheme.textSecondary),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? '勤務エリアを入力してください' : null,
            ),
            const SizedBox(height: 16),

            // 職種カテゴリ
            _label('職種カテゴリ', required: true),
            _dropdown(
              value: _selectedStaffCategory,
              items: _staffCategories,
              onChanged: (v) => setState(() => _selectedStaffCategory = v!),
            ),
            const SizedBox(height: 24),

            // 顔写真
            _label('顔写真', required: false),
            _imagePicker(
              isFace: true,
              image: _faceImage,
              icon: Icons.face,
              label: '顔写真を選択',
              sublabel: '※ 顔が確認できる写真（ぼかし等OK）',
            ),
            const SizedBox(height: 16),

            // PayPay QR
            _label('PayPay QRコード', required: false),
            _imagePicker(
              isFace: false,
              image: _qrCodeImage,
              icon: Icons.qr_code,
              label: 'PayPay QRコードを選択',
              sublabel: '※ PayPayアプリでQRコードを表示してスクリーンショット',
            ),
            const SizedBox(height: 32),

            // ═══════════ 店舗情報（必須） ═══════════
            _sectionTitle('店舗情報（必須）', Icons.store),
            const SizedBox(height: 12),
            _infoBox(
              icon: Icons.info_outline,
              text: 'ユーザーは店舗を検索してスタッフにチップを送ります。店舗情報は必須です。',
              color: AppTheme.teal,
            ),
            const SizedBox(height: 20),

            _label('店舗名', required: true),
            TextFormField(
              controller: _shopNameController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '例: Bar Neon 渋谷',
                prefixIcon: Icon(Icons.store, color: AppTheme.textSecondary),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? '店舗名を入力してください'
                  : null,
            ),
            const SizedBox(height: 16),

            _label('店舗住所', required: true),
            TextFormField(
              controller: _shopAddressController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '例: 東京都渋谷区道玄坂1-2-3',
                prefixIcon: Icon(Icons.location_on, color: AppTheme.textSecondary),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? '店舗住所を入力してください'
                  : null,
            ),
            const SizedBox(height: 16),

            _label('業種カテゴリ', required: true),
            _dropdown(
              value: _selectedShopCategory,
              items: _shopCategories,
              onChanged: (v) => setState(() => _selectedShopCategory = v!),
            ),
            const SizedBox(height: 16),

            _label('店舗説明（任意）', required: false),
            TextFormField(
              controller: _shopDescController,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '例: 渋谷道玄坂の隠れ家バー。',
                prefixIcon:
                    Icon(Icons.description, color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 16),

            _label('問い合わせ情報（任意）', required: false),
            TextFormField(
              controller: _shopContactController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '例: Instagram @shop_name',
                prefixIcon:
                    Icon(Icons.contact_mail, color: AppTheme.textSecondary),
              ),
            ),

            const SizedBox(height: 32),

            // 登録ボタン
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _registerStaff,
                icon: const Icon(Icons.person_add),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('スタッフ登録する', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  // タブ②：ログイン
  // ════════════════════════════════════════════
  Widget _buildLoginTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _headerCard(
            icon: Icons.login,
            title: 'スタッフログイン',
            subtitle: 'メールアドレスとパスワードでログイン',
            color: AppTheme.deepPurple,
          ),
          const SizedBox(height: 24),

          // デモログインボタン
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.teal, AppTheme.teal.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.star, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'デモアカウントで確認',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _demoLogin,
                    icon: const Icon(Icons.person, size: 18),
                    label: const Text('デモスタッフでログイン (Hana)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.teal,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          const Center(
            child: Text(
              '━━━━ または ━━━━',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 32),

          // メールアドレス
          const Text(
            'メールアドレス',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _loginEmailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              hintText: 'example@email.com',
              prefixIcon: Icon(Icons.email, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 16),

          // パスワード
          const Text(
            'パスワード',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _loginPasswordController,
            obscureText: true,
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              hintText: '••••••••',
              prefixIcon: Icon(Icons.lock, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 24),

          // ログインボタン
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _login,
              icon: const Icon(Icons.login),
              label: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('ログイン', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline,
                    color: AppTheme.textSecondary, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'アカウントがない場合は「スタッフ登録」タブから新規登録できます。',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────
  // 共通ウィジェット
  // ────────────────────────────────────────────
  Widget _sectionTitle(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.teal, size: 20),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(text,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          if (required) ...[
            const SizedBox(width: 4),
            const Text('*',
                style: TextStyle(color: AppTheme.payPayRed, fontSize: 14)),
          ],
        ],
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3F6B)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.surfaceCard,
          style: const TextStyle(color: AppTheme.textPrimary),
          items: items
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _imagePicker({
    required bool isFace,
    required XFile? image,
    required IconData icon,
    required String label,
    required String sublabel,
  }) {
    return GestureDetector(
      onTap: () => _pickImage(isFace),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: image != null ? AppTheme.teal : const Color(0xFF2A3F6B),
            width: image != null ? 2 : 1,
          ),
        ),
        child: image != null && !kIsWeb
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.file(File(image.path), fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon,
                      color: image != null
                          ? AppTheme.teal
                          : AppTheme.textSecondary,
                      size: 34),
                  const SizedBox(height: 6),
                  Text(
                    image != null ? '選択済み（タップで変更）' : label,
                    style: TextStyle(
                        color: image != null
                            ? AppTheme.teal
                            : AppTheme.textSecondary,
                        fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(sublabel,
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11),
                      textAlign: TextAlign.center),
                ],
              ),
      ),
    );
  }
}
