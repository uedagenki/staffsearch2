import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';

class StaffProfileEditScreen extends StatefulWidget {
  final StaffModel staff;

  const StaffProfileEditScreen({super.key, required this.staff});

  @override
  State<StaffProfileEditScreen> createState() => _StaffProfileEditScreenState();
}

class _StaffProfileEditScreenState extends State<StaffProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nicknameController;
  late TextEditingController _workLocationController;
  late TextEditingController _shopNameController;
  late TextEditingController _shopAddressController;
  late TextEditingController _shopDescController;
  late TextEditingController _shopContactController;
  late String _selectedJobCategory;
  late String _selectedShopCategory;
  bool _isLoading = false;
  XFile? _newFaceImage;
  String? _currentFaceImageUrl;

  final List<String> _jobCategories = [
    'サービス業', '飲食業', '観光業', 'エンターテインメント', 'その他',
  ];
  final List<String> _shopCategories = [
    '飲食業', 'サービス業', 'エンターテインメント', '観光業', '美容・健康', 'その他',
  ];

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: widget.staff.nickname);
    _workLocationController = TextEditingController(text: widget.staff.workLocation);
    _shopNameController = TextEditingController(text: widget.staff.shopName);
    _shopAddressController = TextEditingController(text: widget.staff.shopAddress);
    _shopDescController = TextEditingController(text: widget.staff.shopDescription ?? '');
    _shopContactController = TextEditingController(text: widget.staff.shopContact ?? '');
    _selectedJobCategory = widget.staff.jobCategory;
    _selectedShopCategory = widget.staff.shopCategory;
    _currentFaceImageUrl = widget.staff.faceImageUrl;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _workLocationController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _shopDescController.dispose();
    _shopContactController.dispose();
    super.dispose();
  }

  // 画像選択
  Future<void> _pickFaceImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      if (picked != null) {
        setState(() {
          _newFaceImage = picked;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('顔写真を選択しました'),
              backgroundColor: AppTheme.successGreen,
              duration: Duration(seconds: 2),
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

  // 画像をbase64エンコード
  Future<String?> _encodeImageToBase64(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      // 新しい顔写真があればbase64エンコード
      String? newFaceImageUrl = _currentFaceImageUrl;
      if (_newFaceImage != null) {
        final base64Image = await _encodeImageToBase64(_newFaceImage!);
        if (base64Image != null) {
          newFaceImageUrl = 'data:image/jpeg;base64,$base64Image';
        }
      }
      
      final provider = context.read<StaffProvider>();
      final updatedStaff = widget.staff.copyWith(
        nickname: _nicknameController.text.trim(),
        workLocation: _workLocationController.text.trim(),
        jobCategory: _selectedJobCategory,
        faceImageUrl: newFaceImageUrl,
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
      
      await provider.updateStaff(updatedStaff);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('プロフィールを更新しました'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('更新エラー: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('プロフィール編集'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顔写真変更セクション
              _buildSectionTitle('顔写真'),
              const SizedBox(height: 12),
              
              GestureDetector(
                onTap: _pickFaceImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _newFaceImage != null 
                          ? AppTheme.primaryPurple 
                          : const Color(0xFF2A3F6B),
                      width: _newFaceImage != null ? 2 : 1,
                    ),
                  ),
                  child: _newFaceImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: FutureBuilder<String?>(
                            future: _encodeImageToBase64(_newFaceImage!),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                return Image.memory(
                                  base64Decode(snapshot.data!),
                                  fit: BoxFit.cover,
                                );
                              }
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                        )
                      : _currentFaceImageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: _currentFaceImageUrl!.startsWith('data:image')
                                  ? Image.memory(
                                      base64Decode(_currentFaceImageUrl!.split(',')[1]),
                                      fit: BoxFit.cover,
                                    )
                                  : Image.network(
                                      _currentFaceImageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _buildPlaceholder(),
                                    ),
                            )
                          : _buildPlaceholder(),
                ),
              ),
              
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'タップして顔写真を変更',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // スタッフ情報セクション
              _buildSectionTitle('スタッフ情報'),
              const SizedBox(height: 12),
              
              _buildTextField(
                controller: _nicknameController,
                label: 'ニックネーム',
                icon: Icons.person,
                validator: (v) => v == null || v.isEmpty ? '入力してください' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _workLocationController,
                label: '勤務地エリア',
                icon: Icons.location_on,
                hint: '例: 渋谷エリア',
                validator: (v) => v == null || v.isEmpty ? '入力してください' : null,
              ),
              const SizedBox(height: 16),
              
              _buildDropdown(
                value: _selectedJobCategory,
                items: _jobCategories,
                label: '職種カテゴリ',
                icon: Icons.work,
                onChanged: (v) => setState(() => _selectedJobCategory = v!),
              ),
              
              const SizedBox(height: 32),
              
              // 店舗情報セクション
              _buildSectionTitle('店舗情報'),
              const SizedBox(height: 12),
              
              _buildTextField(
                controller: _shopNameController,
                label: '店舗名',
                icon: Icons.store,
                validator: (v) => v == null || v.isEmpty ? '入力してください' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _shopAddressController,
                label: '店舗住所',
                icon: Icons.location_city,
                hint: '例: 東京都渋谷区道玄坂2-10-12',
                validator: (v) => v == null || v.isEmpty ? '入力してください' : null,
              ),
              const SizedBox(height: 16),
              
              _buildDropdown(
                value: _selectedShopCategory,
                items: _shopCategories,
                label: '業種カテゴリ',
                icon: Icons.category,
                onChanged: (v) => setState(() => _selectedShopCategory = v!),
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _shopDescController,
                label: '店舗説明（任意）',
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _shopContactController,
                label: '問い合わせ情報（任意）',
                icon: Icons.contact_mail,
                hint: '例: 電話番号、メールアドレスなど',
              ),
              
              const SizedBox(height: 32),
              
              // 保存ボタン
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          '保存する',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo,
          color: AppTheme.textSecondary,
          size: 48,
        ),
        const SizedBox(height: 12),
        const Text(
          '顔写真を選択',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primaryPurple),
        labelStyle: const TextStyle(color: AppTheme.textSecondary),
        hintStyle: const TextStyle(color: AppTheme.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A3F6B)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A3F6B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryPurple, width: 2),
        ),
        filled: true,
        fillColor: AppTheme.surfaceCard,
      ),
      validator: validator,
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required String label,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3F6B)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryPurple),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: value,
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: AppTheme.textSecondary),
                border: InputBorder.none,
              ),
              dropdownColor: AppTheme.surfaceCard,
              style: const TextStyle(color: AppTheme.textPrimary),
              items: items.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
