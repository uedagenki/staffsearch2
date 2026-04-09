import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/staff_model.dart';
import '../models/shop_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';
import 'staff_profile_screen.dart';
import 'shop_profile_screen.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedStaffCategory = 'すべて';
  String _selectedShopCategory = 'すべて';
  String _sortBy = 'デフォルト'; // デフォルト、人気順、近い順
  String _genderFilter = 'すべて'; // すべて、男性、女性、その他
  bool _withPhotoOnly = false; // 顔写真のみ表示

  final List<String> _staffCategories = [
    'すべて', 'サービス業', '飲食業', '観光業', 'エンターテインメント', 'その他',
  ];
  final List<String> _shopCategories = [
    'すべて', '飲食業', 'バー・クラブ', 'サービス業', 'エンターテインメント', '観光業', 'その他',
  ];
  final List<String> _sortOptions = ['デフォルト', '人気順', '近い順'];
  final List<String> _genderOptions = ['すべて', '男性', '女性', 'その他'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('店舗・スタッフ一覧'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.teal,
          labelColor: AppTheme.teal,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.store, size: 18), text: '店舗'),
            Tab(icon: Icon(Icons.person, size: 18), text: 'スタッフ'),
          ],
        ),
      ),
      body: Consumer<StaffProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // ── 検索バー ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: _tabController.index == 0
                        ? '店舗名・住所で検索'
                        : 'ニックネーム・店舗名で検索',
                    prefixIcon: const Icon(Icons.search,
                        color: AppTheme.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppTheme.textSecondary),
                            onPressed: () =>
                                setState(() => _searchQuery = ''),
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),

              // ── カテゴリフィルター ──
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _tabController.index == 0
                      ? _shopCategories.length
                      : _staffCategories.length,
                  itemBuilder: (_, i) {
                    final isShopTab = _tabController.index == 0;
                    final cats =
                        isShopTab ? _shopCategories : _staffCategories;
                    final cat = cats[i];
                    final curCat = isShopTab
                        ? _selectedShopCategory
                        : _selectedStaffCategory;
                    final isSel = cat == curCat;
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (isShopTab) {
                          _selectedShopCategory = cat;
                        } else {
                          _selectedStaffCategory = cat;
                        }
                      }),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppTheme.primaryPurple
                              : AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSel
                                ? AppTheme.teal
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSel
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // ── ソート・フィルター ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // ソート
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _sortBy,
                        decoration: const InputDecoration(
                          labelText: 'ソート',
                          prefixIcon: Icon(Icons.sort, size: 18),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          isDense: true,
                        ),
                        items: _sortOptions.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                        onChanged: (v) => setState(() => _sortBy = v!),
                      ),
                    ),
                    if (_tabController.index == 1) ...[
                      const SizedBox(width: 8),
                      // 性別フィルター（スタッフタブのみ）
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _genderFilter,
                          decoration: const InputDecoration(
                            labelText: '性別',
                            prefixIcon: Icon(Icons.person, size: 18),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            isDense: true,
                          ),
                          items: _genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 12)))).toList(),
                          onChanged: (v) => setState(() => _genderFilter = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 顔写真フィルター
                      InkWell(
                        onTap: () => setState(() => _withPhotoOnly = !_withPhotoOnly),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _withPhotoOnly ? AppTheme.teal : AppTheme.surfaceCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _withPhotoOnly ? AppTheme.teal : const Color(0xFF2A3F6B)),
                          ),
                          child: Icon(
                            Icons.photo_camera,
                            size: 20,
                            color: _withPhotoOnly ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ── タブコンテンツ ──
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // 店舗タブ
                    _buildShopTab(provider),
                    // スタッフタブ
                    _buildStaffTab(provider),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── スタッフ一覧 ──
  Widget _buildStaffTab(StaffProvider provider) {
    var list = provider.staffList;
    
    // カテゴリフィルター
    if (_selectedStaffCategory != 'すべて') {
      list = list.where((s) => s.jobCategory == _selectedStaffCategory).toList();
    }
    
    // 検索フィルター
    if (_searchQuery.isNotEmpty) {
      list = list.where((s) =>
          s.nickname.contains(_searchQuery) ||
          s.workLocation.contains(_searchQuery)).toList();
    }
    
    // 性別フィルター
    if (_genderFilter != 'すべて') {
      list = list.where((s) => s.gender == _genderFilter).toList();
    }
    
    // 顔写真フィルター
    if (_withPhotoOnly) {
      list = list.where((s) => s.faceImageUrl != null && s.faceImageUrl!.isNotEmpty).toList();
    }
    
    // ソート
    if (_sortBy == '人気順') {
      list.sort((a, b) => b.totalTips.compareTo(a.totalTips));
    } else if (_sortBy == '近い順') {
      // TODO: GPS現在地からの距離でソート（現在地取得が必要）
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.person, color: AppTheme.primaryPurple, size: 16),
              const SizedBox(width: 6),
              Text('${list.length}名のスタッフ',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? _emptyView('スタッフが見つかりません', Icons.person_off)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) =>
                      _staffCard(context, list[i]),
                ),
        ),
      ],
    );
  }

  // ── 店舗一覧 ──
  Widget _buildShopTab(StaffProvider provider) {
    var list = provider.shopList;
    
    // カテゴリフィルター
    if (_selectedShopCategory != 'すべて') {
      list = list.where((s) => s.category == _selectedShopCategory).toList();
    }
    
    // 検索フィルター
    if (_searchQuery.isNotEmpty) {
      list = list.where((s) =>
          s.name.contains(_searchQuery) ||
          s.address.contains(_searchQuery) ||
          s.description.contains(_searchQuery)).toList();
    }
    
    // ソート（店舗の人気順は所属スタッフの累計チップで計算）
    if (_sortBy == '人気順') {
      list.sort((a, b) {
        final aTotalTips = a.staffIds.fold<int>(0, (sum, id) {
          final staff = provider.staffList.where((s) => s.id == id).firstOrNull;
          return sum + (staff?.totalTips ?? 0);
        });
        final bTotalTips = b.staffIds.fold<int>(0, (sum, id) {
          final staff = provider.staffList.where((s) => s.id == id).firstOrNull;
          return sum + (staff?.totalTips ?? 0);
        });
        return bTotalTips.compareTo(aTotalTips);
      });
    } else if (_sortBy == '近い順') {
      // TODO: GPS現在地からの距離でソート（現在地取得が必要）
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.store, color: AppTheme.teal, size: 16),
              const SizedBox(width: 6),
              Text('${list.length}店舗',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? _emptyView('店舗が見つかりません', Icons.store_mall_directory)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) =>
                      _shopCard(context, list[i]),
                ),
        ),
      ],
    );
  }

  Widget _emptyView(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 50),
          const SizedBox(height: 12),
          Text(msg,
              style:
                  const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  // ── スタッフカード ──
  Widget _staffCard(BuildContext context, StaffModel staff) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StaffProfileScreen(staff: staff)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: const Color(0xFF2A3F6B).withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // アバター
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.primaryGradient,
                  border: Border.all(color: AppTheme.teal, width: 2),
                ),
                child: ClipOval(child: _staffAvatar(staff, 60)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(staff.nickname,
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color:
                                AppTheme.teal.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(staff.jobCategory,
                              style: const TextStyle(
                                  color: AppTheme.teal, fontSize: 10)),
                        ),
                        // 店舗バッジ（店舗情報があれば表示）
                        if (staff.shopName.trim().isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.primaryPurple.withValues(alpha: 0.6),
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.store, color: AppTheme.primaryPurple, size: 10),
                                SizedBox(width: 3),
                                Text(
                                  '店舗',
                                  style: TextStyle(
                                    color: AppTheme.primaryPurple,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: AppTheme.textSecondary, size: 13),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(staff.workLocation,
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.monetization_on,
                            color: AppTheme.warningAmber, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '累計 ¥${_fmt(staff.totalTips)}',
                          style: const TextStyle(
                              color: AppTheme.warningAmber,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: AppTheme.textSecondary, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── 店舗カード ──
  Widget _shopCard(BuildContext context, ShopModel shop) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ShopProfileScreen(shop: shop)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppTheme.teal.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            // 店舗写真バナー
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16)),
              child: SizedBox(
                height: 100,
                width: double.infinity,
                child: shop.shopImageUrl != null
                    ? Image.network(
                        shop.shopImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _shopImagePlaceholder(),
                      )
                    : _shopImagePlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // 店舗アイコン
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.teal.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppTheme.teal, width: 2),
                    ),
                    child: const Icon(Icons.store,
                        color: AppTheme.teal, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(shop.name,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurple
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(shop.category,
                                  style: const TextStyle(
                                      color: AppTheme.primaryPurple,
                                      fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: AppTheme.textSecondary, size: 12),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(shop.address,
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(shop.description,
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                                height: 1.4),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios,
                      color: AppTheme.textSecondary, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shopImagePlaceholder() {
    return Container(
      color: AppTheme.teal.withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.store,
            color: AppTheme.teal, size: 40),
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
        loadingBuilder: (_, child, p) =>
            p == null ? child : _avatarInitial(staff, size),
        errorBuilder: (_, __, ___) => _avatarInitial(staff, size),
      );
    }
    return _avatarInitial(staff, size);
  }

  Widget _avatarInitial(StaffModel staff, double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: Center(
        child: Text(
          staff.nickname.isNotEmpty
              ? staff.nickname[0].toUpperCase()
              : '?',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.38,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _fmt(int n) =>
      n.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},');
}
