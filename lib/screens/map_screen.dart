import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../models/shop_model.dart';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';
import 'shop_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

// 検索モード
enum SearchMode { shop, staff }

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  ShopModel? _selectedShop;
  String _selectedCategory = 'すべて';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  bool _gpsLocating = false;
  LatLng? _currentLocation;
  SearchMode _searchMode = SearchMode.shop;

  static const LatLng _tokyoCenter = LatLng(35.6762, 139.6503);
  static const LatLng _osakaCenter = LatLng(34.6937, 135.5023);

  final List<String> _shopCategories = [
    'すべて',
    '飲食業',
    'サービス業',
    'エンターテインメント',
    '観光業',
    '美容・健康',
    'その他',
  ];

  final List<String> _staffCategories = [
    'すべて',
    'サービス業',
    '飲食業',
    '観光業',
    'エンターテインメント',
    'その他',
  ];

  List<String> get _categories => _searchMode == SearchMode.shop
      ? _shopCategories
      : _staffCategories;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 2地点間の距離を計算（km単位）
  double _calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }

  // 距離を読みやすい文字列に変換
  String _formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()}m';
    } else {
      return '${distanceKm.toStringAsFixed(1)}km';
    }
  }

  // 近くの店舗を検索
  Future<void> _searchNearbyShops() async {
    // 現在地が未取得の場合はGPSで取得
    if (_currentLocation == null) {
      await _getGpsLocation();
    }
    
    if (_currentLocation == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('現在地を取得できませんでした'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // 検索モードを店舗に切り替え
    setState(() {
      _searchMode = SearchMode.shop;
      _selectedCategory = 'すべて';
      _searchQuery = '';
      _searchController.clear();
      _isSearching = true;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.near_me, color: Colors.white, size: 16),
              SizedBox(width: 8),
              Text('近くの店舗を検索中...'),
            ],
          ),
          backgroundColor: AppTheme.teal,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // 店舗検索結果
  Widget _buildShopSearchResults(List<ShopModel> shops) {
    if (shops.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, color: AppTheme.textSecondary, size: 48),
            SizedBox(height: 12),
            Text(
              '該当する店舗が見つかりません',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: shops.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: Color(0xFF2A3F6B)),
      itemBuilder: (_, i) {
        final shop = shops[i];
        return ListTile(
          dense: true,
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.teal.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.teal, width: 1.5),
            ),
            child: const Icon(Icons.store, color: AppTheme.teal, size: 18),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  shop.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_currentLocation != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _formatDistance(_calculateDistance(_currentLocation!, shop.latLng)),
                    style: const TextStyle(
                      color: AppTheme.primaryPurple,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(
            shop.address,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.teal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${shop.staffIds.length}名',
              style: const TextStyle(
                color: AppTheme.teal,
                fontSize: 10,
              ),
            ),
          ),
          onTap: () {
            setState(() {
              _selectedShop = shop;
              _isSearching = false;
            });
            FocusScope.of(context).unfocus();
            _mapController.move(shop.latLng, 15.0);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShopDetailScreen(shop: shop),
              ),
            );
          },
        );
      },
    );
  }

  // スタッフ検索結果
  Widget _buildStaffSearchResults(
      List<StaffModel> staffs, List<ShopModel> shops) {
    if (staffs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, color: AppTheme.textSecondary, size: 48),
            SizedBox(height: 12),
            Text(
              '該当するスタッフが見つかりません',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: staffs.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: Color(0xFF2A3F6B)),
      itemBuilder: (_, i) {
        final staff = staffs[i];
        return ListTile(
          dense: true,
          leading: staff.faceImageUrl != null
              ? Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryPurple, width: 2),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      staff.faceImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _staffAvatar(staff.nickname),
                    ),
                  ),
                )
              : _staffAvatar(staff.nickname),
          title: Row(
            children: [
              Text(
                staff.nickname,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.verified, color: AppTheme.primaryPurple, size: 14),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                staff.shopName,
                style: const TextStyle(
                  color: AppTheme.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                staff.shopAddress,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              staff.jobCategory,
              style: const TextStyle(
                color: AppTheme.primaryPurple,
                fontSize: 10,
              ),
            ),
          ),
          onTap: () {
            setState(() => _isSearching = false);
            FocusScope.of(context).unfocus();
            
            // スタッフの所属店舗を探す
            final staffShop = shops.firstWhere(
              (s) => s.name == staff.shopName && s.address == staff.shopAddress,
              orElse: () => shops.first,
            );
            
            _mapController.move(staff.latLng, 15.0);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShopDetailScreen(shop: staffShop),
              ),
            );
          },
        );
      },
    );
  }

  Widget _staffAvatar(String name) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.primaryGradient,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // GPS位置取得（実際の位置情報取得）
  Future<void> _getGpsLocation() async {
    setState(() => _gpsLocating = true);
    try {
      // Web版は直接位置情報を取得
      if (kIsWeb) {
        try {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('位置情報の取得がタイムアウトしました。ブラウザで位置情報の許可を確認してください。');
            },
          );
          
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
            _gpsLocating = false;
          });
          _mapController.move(_currentLocation!, 15.0);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.my_location, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text('現在地: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}'),
                  ],
                ),
                backgroundColor: AppTheme.teal,
                duration: const Duration(seconds: 3),
              ),
            );
          }
          return;
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Web位置情報取得エラー: $e');
          }
          throw Exception('ブラウザで位置情報の許可が必要です: ${e.toString()}');
        }
      }

      // モバイル版の処理
      // 位置情報サービスが有効かチェック
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('位置情報サービスが無効です。設定で有効にしてください。');
      }

      // 位置情報の権限をチェック
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('位置情報の権限が拒否されました');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('位置情報の権限が永続的に拒否されています。設定から許可してください。');
      }

      // 現在地を取得
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _gpsLocating = false;
      });
      _mapController.move(_currentLocation!, 15.0);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.my_location, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text('現在地: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}'),
              ],
            ),
            backgroundColor: AppTheme.teal,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() => _gpsLocating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('位置情報の取得に失敗: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StaffProvider>(
      builder: (context, provider, _) {
        final shops = provider.groupedShops;
        final staffList = provider.staffList;

        // 店舗フィルター
        var filteredShops = shops.where((shop) {
          final catOk =
              _selectedCategory == 'すべて' || shop.category == _selectedCategory;
          final q = _searchQuery.trim().toLowerCase();
          final searchOk = q.isEmpty ||
              shop.name.toLowerCase().contains(q) ||
              shop.address.toLowerCase().contains(q) ||
              shop.category.toLowerCase().contains(q) ||
              shop.description.toLowerCase().contains(q);
          return catOk && searchOk;
        }).toList();

        // 現在地が設定されている場合、距離順にソート
        if (_currentLocation != null) {
          filteredShops.sort((a, b) {
            final distA = _calculateDistance(_currentLocation!, a.latLng);
            final distB = _calculateDistance(_currentLocation!, b.latLng);
            return distA.compareTo(distB);
          });
        }

        // スタッフフィルター
        final filteredStaff = staffList.where((staff) {
          final catOk = _selectedCategory == 'すべて' ||
              staff.jobCategory == _selectedCategory;
          final q = _searchQuery.trim().toLowerCase();
          final searchOk = q.isEmpty ||
              staff.nickname.toLowerCase().contains(q) ||
              staff.shopName.toLowerCase().contains(q) ||
              staff.shopAddress.toLowerCase().contains(q) ||
              staff.workLocation.toLowerCase().contains(q);
          return catOk && searchOk;
        }).toList();

        return Scaffold(
          body: Stack(
            children: [
              // ── 地図本体 ──
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _tokyoCenter,
                  initialZoom: 12.5,
                  onTap: (_, __) {
                    setState(() {
                      _selectedShop = null;
                      if (_isSearching) {
                        _isSearching = false;
                        FocusScope.of(context).unfocus();
                      }
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.staffsearch.app',
                  ),

                  // 現在地マーカー（大きく目立つデザイン）
                  if (_currentLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _currentLocation!,
                          width: 80,
                          height: 80,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // 外側の脈打つ円
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryPurple.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // 中間の円
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryPurple.withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // 内側のコア
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryPurple,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryPurple.withValues(alpha: 0.8),
                                      blurRadius: 12,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                  // 店舗マーカー（店舗モード）
                  if (_searchMode == SearchMode.shop)
                    MarkerLayer(
                      markers: filteredShops.map((shop) {
                        final isSel = _selectedShop?.id == shop.id;
                        return Marker(
                          point: shop.latLng,
                          width: isSel ? 74 : 62,
                          height: isSel ? 74 : 62,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selectedShop = shop);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ShopDetailScreen(shop: shop),
                                ),
                              );
                            },
                            child: _ShopMapMarker(
                              shop: shop,
                              isSelected: isSel,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  // スタッフマーカー（スタッフモード）
                  if (_searchMode == SearchMode.staff)
                    MarkerLayer(
                      markers: filteredStaff.map((staff) {
                        return Marker(
                          point: staff.latLng,
                          width: 60,
                          height: 70,
                          child: GestureDetector(
                            onTap: () {
                              // スタッフの店舗詳細画面に移動
                              final staffShop = shops.firstWhere(
                                (s) => s.name == staff.shopName && s.address == staff.shopAddress,
                                orElse: () => shops.first,
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ShopDetailScreen(shop: staffShop),
                                ),
                              );
                            },
                            child: _StaffMapMarker(staff: staff),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),

              // ── 上部グラデーション ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 210,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.surfaceDark.withValues(alpha: 0.97),
                        AppTheme.surfaceDark.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // ── ヘッダーUI ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ロゴ・エリアチップ・GPS
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Row(
                          children: [
                            // ロゴ
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'StaffSearch',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // エリアチップ
                            _AreaChip(
                              label: '東京',
                              icon: Icons.location_city,
                              onTap: () =>
                                  _mapController.move(_tokyoCenter, 12.5),
                            ),
                            const SizedBox(width: 6),
                            _AreaChip(
                              label: '大阪',
                              icon: Icons.location_city,
                              onTap: () =>
                                  _mapController.move(_osakaCenter, 12.5),
                            ),

                            const Spacer(),

                            // 近くの店舗検索ボタン
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _gpsLocating ? null : _searchNearbyShops,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.teal.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        spreadRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.near_me,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        '近くの店舗',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // GPSボタン
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _gpsLocating ? null : _getGpsLocation,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceCard.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF2A3F6B),
                                    ),
                                  ),
                                  child: _gpsLocating
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                                AppTheme.teal),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.my_location,
                                          color: AppTheme.teal,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 検索モード切り替え
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchMode = SearchMode.shop;
                                    _selectedCategory = 'すべて';
                                    _searchQuery = '';
                                    _searchController.clear();
                                  });
                                },
                                child: Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: _searchMode == SearchMode.shop
                                        ? AppTheme.teal
                                        : AppTheme.surfaceCard.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _searchMode == SearchMode.shop
                                          ? AppTheme.teal
                                          : const Color(0xFF2A3F6B),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.store,
                                        size: 16,
                                        color: _searchMode == SearchMode.shop
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '店舗',
                                        style: TextStyle(
                                          color: _searchMode == SearchMode.shop
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                          fontSize: 13,
                                          fontWeight: _searchMode == SearchMode.shop
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchMode = SearchMode.staff;
                                    _selectedCategory = 'すべて';
                                    _searchQuery = '';
                                    _searchController.clear();
                                  });
                                },
                                child: Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: _searchMode == SearchMode.staff
                                        ? AppTheme.primaryPurple
                                        : AppTheme.surfaceCard.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _searchMode == SearchMode.staff
                                          ? AppTheme.primaryPurple
                                          : const Color(0xFF2A3F6B),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 16,
                                        color: _searchMode == SearchMode.staff
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'スタッフ',
                                        style: TextStyle(
                                          color: _searchMode == SearchMode.staff
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                          fontSize: 13,
                                          fontWeight: _searchMode == SearchMode.staff
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 検索バー
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceCard.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF2A3F6B)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              const Icon(Icons.search,
                                  color: AppTheme.textSecondary, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary),
                                  decoration: InputDecoration(
                                    hintText: _searchMode == SearchMode.shop
                                        ? '店舗名・住所で検索'
                                        : 'スタッフ名・店舗名で検索',
                                    hintStyle: const TextStyle(
                                        color: AppTheme.textSecondary),
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      _searchQuery = v;
                                      _isSearching = v.trim().isNotEmpty;
                                    });
                                  },
                                  onTap: () => setState(() => _isSearching = true),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _searchMode == SearchMode.shop
                                      ? '${filteredShops.length}店'
                                      : '${filteredStaff.length}名',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // カテゴリフィルター
                      SizedBox(
                        height: 34,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _categories.length,
                          itemBuilder: (_, i) {
                            final cat = _categories[i];
                            final isSelected = _selectedCategory == cat;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedCategory = cat),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.teal
                                      : AppTheme.surfaceCard.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.teal
                                        : const Color(0xFF2A3F6B),
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textPrimary,
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── 検索結果リスト ──
              if (_isSearching && _searchQuery.trim().isNotEmpty)
                Positioned(
                  top: 260,
                  left: 16,
                  right: 16,
                  bottom: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2A3F6B)),
                    ),
                    child: _searchMode == SearchMode.shop
                        ? _buildShopSearchResults(filteredShops)
                        : _buildStaffSearchResults(filteredStaff, shops),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── エリアチップ ──
class _AreaChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _AreaChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF2A3F6B)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.textSecondary, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 店舗マップマーカー ──
class _ShopMapMarker extends StatelessWidget {
  final ShopModel shop;
  final bool isSelected;

  const _ShopMapMarker({required this.shop, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 62.0 : 52.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.surfaceCard,
            border: Border.all(
              color: isSelected ? AppTheme.warningAmber : AppTheme.teal,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.teal.withValues(alpha: 0.5),
                blurRadius: isSelected ? 14 : 6,
                spreadRadius: isSelected ? 3 : 0,
              ),
            ],
          ),
          child: ClipOval(child: _buildShopImage(size)),
        ),
        CustomPaint(
          size: const Size(12, 7),
          painter: _PinPainter(
            color: isSelected ? AppTheme.warningAmber : AppTheme.teal,
          ),
        ),
      ],
    );
  }

  Widget _buildShopImage(double size) {
    if (shop.shopImageUrl != null) {
      return Image.network(
        shop.shopImageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, p) => p == null ? child : _shopIcon(size),
        errorBuilder: (_, __, ___) => _shopIcon(size),
      );
    }
    return _shopIcon(size);
  }

  Widget _shopIcon(double size) => Container(
        width: size,
        height: size,
        color: AppTheme.teal.withValues(alpha: 0.15),
        child: Icon(Icons.store, color: AppTheme.teal, size: size * 0.5),
      );
}

// ── スタッフマップマーカー ──
class _StaffMapMarker extends StatelessWidget {
  final StaffModel staff;

  const _StaffMapMarker({required this.staff});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryPurple, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withValues(alpha: 0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: staff.faceImageUrl != null
                ? Image.network(
                    staff.faceImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildInitial(),
                  )
                : _buildInitial(),
          ),
        ),
        CustomPaint(
          size: const Size(12, 7),
          painter: _PinPainter(color: AppTheme.primaryPurple),
        ),
      ],
    );
  }

  Widget _buildInitial() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Center(
        child: Text(
          staff.nickname.isNotEmpty ? staff.nickname[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ── ピンの三角形 ──
class _PinPainter extends CustomPainter {
  final Color color;
  _PinPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = ui.Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => color != oldDelegate.color;
}
