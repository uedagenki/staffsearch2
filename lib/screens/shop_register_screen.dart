import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';

class ShopRegisterScreen extends StatefulWidget {
  const ShopRegisterScreen({super.key});

  @override
  State<ShopRegisterScreen> createState() => _ShopRegisterScreenState();
}

class _ShopRegisterScreenState extends State<ShopRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();
  String _selectedCategory = '飲食業';
  bool _isLoading = false;

  final double _latitude = 35.6762;
  final double _longitude = 139.6503;

  final List<String> _categories = [
    '飲食業', 'サービス業', 'エンターテインメント', '観光業', '美容・健康', 'その他',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final provider = context.read<StaffProvider>();
      final shopCode = await provider.registerShop(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        address: _addressController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        category: _selectedCategory,
        contactInfo: _contactController.text.trim().isEmpty
            ? null
            : _contactController.text.trim(),
      );
      if (mounted) { _showComplete(shopCode); }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showComplete(String shopCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.store, color: AppTheme.teal, size: 56),
            SizedBox(height: 8),
            Text('店舗登録完了！',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('地図にすぐ表示されます！\n以下の店舗コードを保存してください。',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                const Text('店舗コード', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Text(shopCode, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4)),
              ]),
            ),
          ],
        ),
        actions: [
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('完了'),
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('店舗登録')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16)),
                child: const Row(children: [
                  Icon(Icons.store, color: Colors.white, size: 28),
                  SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('店舗登録', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('登録後すぐに地図上に店舗ピンが表示されます', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  )),
                ]),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.teal.withValues(alpha: 0.3))),
                child: const Row(children: [
                  Icon(Icons.info_outline, color: AppTheme.teal, size: 20),
                  SizedBox(width: 8),
                  Expanded(child: Text(
                    '登録後すぐに地図上のピンとして公開されます。',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12))),
                ]),
              ),
              const SizedBox(height: 24),
              _label('店舗名', required: true),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: '例: Bar Neon 渋谷',
                  prefixIcon: Icon(Icons.store, color: AppTheme.textSecondary)),
                validator: (v) => (v == null || v.isEmpty) ? '店舗名を入力してください' : null,
              ),
              const SizedBox(height: 16),
              _label('店舗説明', required: true),
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: AppTheme.textPrimary),
                maxLines: 3,
                decoration: const InputDecoration(hintText: '例: 渋谷道玄坂の隠れ家バー。',
                  prefixIcon: Icon(Icons.description, color: AppTheme.textSecondary)),
                validator: (v) => (v == null || v.isEmpty) ? '店舗説明を入力してください' : null,
              ),
              const SizedBox(height: 16),
              _label('住所・エリア', required: true),
              TextFormField(
                controller: _addressController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: '例: 渋谷区 道玄坂エリア',
                  prefixIcon: Icon(Icons.location_on, color: AppTheme.textSecondary)),
                validator: (v) => (v == null || v.isEmpty) ? '住所・エリアを入力してください' : null,
              ),
              const SizedBox(height: 16),
              _label('業種カテゴリ', required: true),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2A3F6B))),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    dropdownColor: AppTheme.surfaceCard,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    items: _categories.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) { setState(() => _selectedCategory = v); }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('問い合わせ情報（任意）', required: false),
              TextFormField(
                controller: _contactController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: '例: Instagram @shop_name',
                  prefixIcon: Icon(Icons.contact_mail, color: AppTheme.textSecondary)),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _register,
                  icon: const Icon(Icons.store),
                  label: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('店舗登録する', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        if (required) ...[
          const SizedBox(width: 4),
          const Text('*', style: TextStyle(color: AppTheme.payPayRed, fontSize: 14)),
        ],
      ]),
    );
  }
}
