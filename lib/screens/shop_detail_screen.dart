import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_model.dart';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';
import 'staff_profile_screen.dart';

class ShopDetailScreen extends StatelessWidget {
  final ShopModel shop;

  const ShopDetailScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ヘッダー（店舗情報）
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                shop.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // 店舗画像またはグラデーション背景
                  shop.shopImageUrl != null
                      ? Image.network(
                          shop.shopImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _gradientBackground(),
                        )
                      : _gradientBackground(),
                  // グラデーションオーバーレイ
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppTheme.surfaceDark.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 店舗詳細情報
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // カテゴリバッジ
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.teal.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.teal.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.category,
                            color: AppTheme.teal, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          shop.category,
                          style: const TextStyle(
                            color: AppTheme.teal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 住所
                  _infoRow(Icons.location_on, shop.address),
                  const SizedBox(height: 12),

                  // 店舗説明
                  if (shop.description.trim().isNotEmpty) ...[
                    _infoRow(Icons.description, shop.description),
                    const SizedBox(height: 12),
                  ],

                  // 問い合わせ情報
                  if (shop.contactInfo != null &&
                      shop.contactInfo!.trim().isNotEmpty) ...[
                    _infoRow(Icons.contact_mail, shop.contactInfo!),
                    const SizedBox(height: 12),
                  ],

                  const Divider(height: 32, color: Color(0xFF2A3F6B)),

                  // セクションタイトル
                  Row(
                    children: [
                      const Icon(Icons.people,
                          color: AppTheme.primaryPurple, size: 24),
                      const SizedBox(width: 8),
                      const Text(
                        '在籍スタッフ',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'スタッフをタップしてチップを送る',
                    style: TextStyle(
                      color: AppTheme.textSecondary.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // 所属スタッフ一覧
          Consumer<StaffProvider>(
            builder: (context, provider, _) {
              final staffList = provider.getStaffByShop(shop);

              if (staffList.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_off,
                            color: AppTheme.textSecondary, size: 48),
                        SizedBox(height: 12),
                        Text(
                          '在籍スタッフがいません',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final staff = staffList[index];
                      return _staffCard(context, staff);
                    },
                    childCount: staffList.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _gradientBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryPurple,
            AppTheme.deepPurple,
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.store, color: Colors.white70, size: 80),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.textSecondary, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _staffCard(BuildContext context, StaffModel staff) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2A3F6B),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StaffProfileScreen(staff: staff),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // スタッフアバター
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.primaryGradient,
                    border: Border.all(color: AppTheme.teal, width: 2),
                  ),
                  child: ClipOval(
                    child: staff.faceImageUrl != null
                        ? Image.network(
                            staff.faceImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _avatarInitial(staff.nickname),
                          )
                        : _avatarInitial(staff.nickname),
                  ),
                ),
                const SizedBox(width: 14),

                // スタッフ情報
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            staff.nickname,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.teal.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              staff.jobCategory,
                              style: const TextStyle(
                                color: AppTheme.teal,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.monetization_on,
                              color: AppTheme.warningAmber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '累計 ¥${_formatNumber(staff.totalTips)}',
                            style: const TextStyle(
                              color: AppTheme.warningAmber,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 矢印アイコン
                const Icon(Icons.arrow_forward_ios,
                    color: AppTheme.textSecondary, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarInitial(String name) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    return number
        .toString()
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}
