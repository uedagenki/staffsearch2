import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_model.dart';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';
import 'staff_profile_screen.dart';

class ShopProfileScreen extends StatelessWidget {
  final ShopModel shop;

  const ShopProfileScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceDark,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ──
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.surfaceCard,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // 背景グラデーション or 店舗写真
                  shop.shopImageUrl != null
                      ? Image.network(
                          shop.shopImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _gradientBg(),
                        )
                      : _gradientBg(),
                  // 暗いオーバーレイ
                  Container(color: Colors.black.withValues(alpha: 0.45)),
                  // 店舗アイコン＋名前
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 60,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.teal.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.store,
                                  color: Colors.white, size: 26),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                shop.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                        color: Colors.black54,
                                        blurRadius: 4)
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // カテゴリバッジ
                  Positioned(
                    top: 12,
                    right: 16,
                    child: SafeArea(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.teal.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          shop.category,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── コンテンツ ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 店舗説明
                  _sectionTitle('店舗について', Icons.info_outline),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      shop.description,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 場所
                  _infoCard(
                    icon: Icons.location_on,
                    iconColor: AppTheme.teal,
                    title: '住所・エリア',
                    content: shop.address,
                  ),
                  const SizedBox(height: 12),

                  // 問い合わせ
                  if (shop.contactInfo != null &&
                      shop.contactInfo!.isNotEmpty) ...[
                    _infoCard(
                      icon: Icons.contact_phone,
                      iconColor: AppTheme.warningAmber,
                      title: '問い合わせ',
                      content: shop.contactInfo!,
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 店舗コード
                  _infoCard(
                    icon: Icons.tag,
                    iconColor: AppTheme.primaryPurple,
                    title: '店舗コード',
                    content: shop.shopCode,
                  ),
                  const SizedBox(height: 24),

                  // ── 在籍スタッフ ──
                  Consumer<StaffProvider>(
                    builder: (context, provider, _) {
                      final staffList = provider.staffList
                          .where((s) => shop.staffIds.contains(s.id))
                          .toList();
                      if (staffList.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                              '在籍スタッフ (${staffList.length}名)',
                              Icons.people),
                          const SizedBox(height: 12),
                          ...staffList
                              .map((s) => _staffTile(context, s))
                              ,
                        ],
                      );
                    },
                  ),

                  // プライバシーノーティス
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          AppTheme.primaryPurple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.primaryPurple
                              .withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.shield,
                            color: AppTheme.primaryPurple, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'スタッフの個人情報は保護されています。',
                            style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradientBg() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.deepPurple, AppTheme.darkTeal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.teal, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 2),
                Text(content,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _staffTile(BuildContext context, StaffModel staff) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StaffProfileScreen(staff: staff)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppTheme.primaryPurple.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            // アバター
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.primaryGradient,
                border: Border.all(color: AppTheme.teal, width: 2),
              ),
              child: ClipOval(child: _staffAvatar(staff, 48)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(staff.nickname,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(staff.jobCategory,
                      style: const TextStyle(
                          color: AppTheme.teal, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: AppTheme.textSecondary, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _staffAvatar(StaffModel staff, double size) {
    if (staff.faceImageUrl != null) {
      return Image.network(
        staff.faceImageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _staffInitial(staff, size),
      );
    }
    return _staffInitial(staff, size);
  }

  Widget _staffInitial(StaffModel staff, double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: Center(
        child: Text(
          staff.nickname.isNotEmpty ? staff.nickname[0].toUpperCase() : '?',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.38,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

}
