import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/staff_model.dart';
import '../models/shop_model.dart';

class StaffProvider extends ChangeNotifier {
  List<StaffModel> _staffList = [];
  List<ShopModel> _shopList = [];
  List<TipHistory> _tipHistories = [];
  bool _isLoading = false;
  String? _currentStaffId; // ログイン中スタッフID
  bool _isAdminMode = false;

  List<StaffModel> get staffList => _staffList
      .where((s) => s.status == StaffStatus.active)
      .toList();

  List<StaffModel> get allStaffList => _staffList;
  List<ShopModel> get shopList => _shopList
      .where((s) => s.status == ShopStatus.active)
      .toList();
  List<ShopModel> get allShopList => _shopList;
  List<TipHistory> get tipHistories => _tipHistories;
  bool get isLoading => _isLoading;
  bool get isStaffLoggedIn => _currentStaffId != null;
  bool get isAdminMode => _isAdminMode;

  StaffModel? get currentStaff {
    if (_currentStaffId == null) return null;
    try {
      return _staffList.firstWhere((s) => s.id == _currentStaffId);
    } catch (_) {
      return null;
    }
  }

  // 店舗グループ化：同じ店舗名+住所のスタッフをグループ化
  List<ShopModel> get groupedShops {
    final shopMap = <String, List<StaffModel>>{};
    
    // アクティブなスタッフのみをグループ化
    for (final staff in staffList) {
      if (staff.shopName.trim().isEmpty) continue;
      
      // 店舗識別キー: 店舗名 + 住所
      final key = '${staff.shopName.trim()}|||${staff.shopAddress.trim()}';
      
      if (!shopMap.containsKey(key)) {
        shopMap[key] = [];
      }
      shopMap[key]!.add(staff);
    }
    
    // ShopModelリストを生成
    final shops = <ShopModel>[];
    shopMap.forEach((key, staffList) {
      if (staffList.isEmpty) return;
      
      final firstStaff = staffList.first;
      shops.add(ShopModel(
        id: 'shop_${key.hashCode}',
        name: firstStaff.shopName,
        description: firstStaff.shopDescription ?? '',
        address: firstStaff.shopAddress,
        latitude: firstStaff.latitude,
        longitude: firstStaff.longitude,
        shopImageUrl: firstStaff.shopImageUrl,
        category: firstStaff.shopCategory,
        status: ShopStatus.active,
        registeredAt: firstStaff.registeredAt,
        shopCode: 'SHOP${key.hashCode.abs()}',
        contactInfo: firstStaff.shopContact,
        staffIds: staffList.map((s) => s.id).toList(),
      ));
    });
    
    return shops;
  }
  
  // 特定店舗の所属スタッフを取得
  List<StaffModel> getStaffByShop(ShopModel shop) {
    return _staffList
        .where((s) => shop.staffIds.contains(s.id))
        .where((s) => s.status == StaffStatus.active)
        .toList();
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _loadFromStorage();

    // デモスタッフを常に最新状態でマージ（固定IDで管理）
    final demoStaffIds = [
      'demo_tokyo_001','demo_tokyo_002','demo_tokyo_003','demo_tokyo_004','demo_tokyo_005',
      'demo_osaka_001','demo_osaka_002','demo_osaka_003','demo_osaka_004','demo_osaka_005',
    ];
    final demoShopIds = [
      'demo_shop_tokyo_001','demo_shop_tokyo_002','demo_shop_tokyo_003',
      'demo_shop_tokyo_004','demo_shop_tokyo_005',
      'demo_shop_osaka_001','demo_shop_osaka_002','demo_shop_osaka_003',
      'demo_shop_osaka_004','demo_shop_osaka_005',
    ];
    // 既存のデモ以外スタッフ・店舗を保持
    final userStaff = _staffList.where((s) => !demoStaffIds.contains(s.id)).toList();
    final userShops = _shopList.where((s) => !demoShopIds.contains(s.id)).toList();
    _loadSampleData();
    _loadSampleShops();
    // ユーザー登録スタッフ・店舗を追加
    _staffList.addAll(userStaff);
    _shopList.addAll(userShops);

    _isLoading = false;
    notifyListeners();
  }

  void _loadSampleData() {
    final now = DateTime.now();
    _staffList = [
      // ===== 東京エリア =====
      StaffModel(
        id: 'demo_tokyo_001',
        nickname: 'Hana',
        workLocation: '渋谷区 道玄坂エリア',
        latitude: 35.6580,
        longitude: 139.6994,
        jobCategory: 'サービス業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 30)),
        totalTips: 3200,
        staffCode: 'SS001',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_3Hk9Ls',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=ArV4cmScHJwmvpqMFinzC0Cx32OzQmkL3djN4Q8zw1OV4G07VUXRx2%2Fnz3g1%2BnUYhgn%2FQxT%2BjFQ7uIXzHjlVgszozm6V5gaH7pYbC34fUudMA%2B5jZhqEc39m%2FYa%2BM1j4kaG6GCWFEPmbk9PcmJmGlmx8iBAW%2F8hNfA%3D%3D&u2=Bs9pP2IHuNsdeVXB&width=400',
        shopName: 'Bar Neon 渋谷',
        shopAddress: '東京都渋谷区道玄坂1-2-3',
        shopCategory: '飲食業',
        shopDescription: '渋谷道玄坂の隠れ家バー',
      ),
      StaffModel(
        id: 'demo_tokyo_002',
        nickname: 'Riku',
        workLocation: '新宿区 歌舞伎町エリア',
        latitude: 35.6938,
        longitude: 139.7034,
        jobCategory: '飲食業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 15)),
        totalTips: 5800,
        staffCode: 'SS002',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_4Jm2Nt',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=IY%2B7pCRSTdlUIvuBtxXC4%2FdElgCigGG4KXHq5qBlABc%2BW3q1Esc9i1txPUNFwooZlLiW8d11nssm6yF1YrFUSJSsIQw37r2Tav5xCeOfFCQo3w%3D%3D&u2=eM%2BmLMe3Qohu9iO%2F&width=400',
        shopName: 'Izakaya Sakura',
        shopAddress: '東京都新宿区歌舞伎町1-1-1',
        shopCategory: '飲食業',
        shopDescription: '歌舞伎町の活気あふれる居酒屋',
      ),
      StaffModel(
        id: 'demo_tokyo_003',
        nickname: 'Mio',
        workLocation: '港区 六本木エリア',
        latitude: 35.6627,
        longitude: 139.7314,
        jobCategory: 'サービス業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 7)),
        totalTips: 1500,
        staffCode: 'SS003',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_5Kn3Ou',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=Ro4eniC03kkFQm2uAcTSDfgGNEcijBhrJWyL%2FOoiGTn67Tnp7bYNVU8tkawit1lmRZwsF%2BvsyhEtvh612WnQWwswxJThF96QMqoEztDxlm8EApDpupM4LBjLG%2FQapyvTB2qsu8hmb2nlG14JmgRG2QJrNesw95VhTFnFdj3e%2BYRLIV4%3D&u2=UYFaJnRaMFJX3T5%2F&width=400',
        shopName: 'Club Roppongi Hills',
        shopAddress: '東京都港区六本木6-10-1',
        shopCategory: 'エンターテインメント',
        shopDescription: '六本木ヒルズの高級クラブ',
      ),
      StaffModel(
        id: 'demo_tokyo_004',
        nickname: 'Kai',
        workLocation: '台東区 浅草エリア',
        latitude: 35.7147,
        longitude: 139.7966,
        jobCategory: '観光業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 60)),
        totalTips: 9100,
        staffCode: 'SS004',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_6Lp4Pv',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=r0JWr9VCMQi27IO8E0zmr%2FtmF17wh4Rq7B1URg8k8yGoxsSxxqpPEyw4r9nl%2Fh%2Fk6nIJlpd7C3T8PGjUNBbtmnrbKl9FYjrplqbV1nzzQGYM54wOTK94G1aDWZGscDRQEpnf%2F6%2FA8ZOWEGfccSJhSU0BE1kNkoUtaA%3D%3D&u2=c4BadwLymPLw7dxX&width=400',
        shopName: 'Asakusa Guide Center',
        shopAddress: '東京都台東区浅草2-3-1',
        shopCategory: '観光業',
        shopDescription: '浅草観光案内所',
      ),
      StaffModel(
        id: 'demo_tokyo_005',
        nickname: 'Sora',
        workLocation: '江東区 お台場エリア',
        latitude: 35.6267,
        longitude: 139.7756,
        jobCategory: 'エンターテインメント',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 3)),
        totalTips: 4200,
        staffCode: 'SS005',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_7Mq5Qw',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=FRJz54UQo6y77EwGGm21q%2B96xEhjJZMj4Xqje9EJz%2F7fANptJiC8DIBaGbF7iMgWxuvvUQ9jDn3pQysD%2F6AXwRnc0AUfnqIghxa%2BjS31ocM9mfWEAj913G8oZlYui%2BQ6JxlaLjq4mT1YsaZkTUSk3mHkbJWpRNeSWg%3D%3D&u2=wED%2BFTp%2FZOq4Ne3Q&width=400',
        shopName: 'Odaiba Entertainment Complex',
        shopAddress: '東京都江東区青海1-1-10',
        shopCategory: 'エンターテインメント',
        shopDescription: 'お台場の総合エンターテインメント施設',
      ),
      // ===== 大阪エリア =====
      StaffModel(
        id: 'demo_osaka_001',
        nickname: 'Yuki',
        workLocation: '大阪市 道頓堀エリア',
        latitude: 34.6687,
        longitude: 135.5022,
        jobCategory: '飲食業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 20)),
        totalTips: 6700,
        staffCode: 'SS006',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_8Nr6Rx',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=BJfWJwQ90oRDi%2FH926zjrkgamuia0CZZ8HP78BFgNRvgeWmz%2Fzpf2spvcYuHR4dCfixC013mZqVfzcnKsH8PjxR8VKf4rsgOI%2Fj0S2ZRxhvNyZfUt6pRKU1SPcNEthCngRnelvlwOf%2Fsg%2BsCBLdTdmS8N7R%2B7sLluw%3D%3D&u2=diIhYkrHyReuIReW&width=400',
        shopName: 'Dotonbori Takoyaki',
        shopAddress: '大阪府大阪市中央区道頓堀1-7-21',
        shopCategory: '飲食業',
        shopDescription: '道頓堀名物たこ焼き店',
      ),
      StaffModel(
        id: 'demo_osaka_002',
        nickname: 'Ren',
        workLocation: '大阪市 心斎橋エリア',
        latitude: 34.6726,
        longitude: 135.5019,
        jobCategory: 'サービス業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 45)),
        totalTips: 8300,
        staffCode: 'SS007',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_9Os7Sy',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=fI3Q%2FQtp%2F9%2F%2Fs1o%2BGQFEmtsDZATHnzqrRUYGz7jQVV1mO9zLzkVAZkH2jCjk2CfQLoQMJOeJMOLDu%2BDJ50UphMkku1I8iHXEtL7cxg5upd%2BgzM5fDuJu1eqz4v6uAZzwZCvmbRW3eO0a5glbTqdnSOxzcC%2FN9Edtpw%3D%3D&u2=L%2FRmQe%2BLQj5KBvOb&width=400',
        shopName: 'Shinsaibashi Beauty Salon',
        shopAddress: '大阪府大阪市中央区心斎橋筋1-2-3',
        shopCategory: '美容・健康',
        shopDescription: '心斎橋の人気サロン',
      ),
      StaffModel(
        id: 'demo_osaka_003',
        nickname: 'Nana',
        workLocation: '大阪市 梅田エリア',
        latitude: 34.7024,
        longitude: 135.4959,
        jobCategory: 'エンターテインメント',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 10)),
        totalTips: 2100,
        staffCode: 'SS008',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_0Pt8Tz',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=Q6A%2BKCxAN%2B5BcUJMGGRqybhV0D9d9KfNOHOIYLaTDMHHuzJZ7MJ2uH8ohX2jstNyN81ox7e0AOyGi9UpGhuuoUBVatr4Bi%2Fd4vkRH5dI%2Bg%3D%3D&u2=qFPLzf7ezTO9mM2k&width=400',
        shopName: 'Umeda Karaoke Paradise',
        shopAddress: '大阪府大阪市北区茶屋町19-19',
        shopCategory: 'エンターテインメント',
        shopDescription: '梅田の大型カラオケ店',
      ),
      StaffModel(
        id: 'demo_osaka_004',
        nickname: 'Taro',
        workLocation: '大阪市 難波エリア',
        latitude: 34.6644,
        longitude: 135.5011,
        jobCategory: '観光業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 5)),
        totalTips: 1800,
        staffCode: 'SS009',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_1Qu9Ua',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=KvWGm%2FWVpyPqRwShgO5BuLQAgoF3ZeHja2Zf%2FrYMviCmKvsPsluUhRfR%2FK6y1OuabTsRCYv4Z4Bz48UzH9vA7FQEZ7y5a1WgCKPlWytTJ91f58lGc9ZPvyIe5QNQhdWU1dVVpomU6Ih2tfmv9GMyvnseVShJXXJhhw%3D%3D&u2=Nmelc85Se3dAcGLG&width=400',
        shopName: 'Namba Tourist Info',
        shopAddress: '大阪府大阪市中央区難波5-1-60',
        shopCategory: '観光業',
        shopDescription: '難波観光案内所',
      ),
      StaffModel(
        id: 'demo_osaka_005',
        nickname: 'Ami',
        workLocation: '大阪市 天王寺エリア',
        latitude: 34.6469,
        longitude: 135.5139,
        jobCategory: 'サービス業',
        status: StaffStatus.active,
        registeredAt: now.subtract(const Duration(days: 25)),
        totalTips: 4500,
        staffCode: 'SS010',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_2Rv0Vb',
        faceImageUrl: 'https://sspark.genspark.ai/cfimages?u1=5OQJD4zLnL%2FPz8mdbACS%2FsBzQx44jWb3B2gbKMTxo5PMqT1ZZ%2BmfGzae579Pt%2BefydMYlXAZJkibOd2sT7AvuYUYcBbbWRWpQ2X6BtgbBH2GUdeb0hVtXiEvKAr5ncAwVwDNqTwPzBmVoQDiQ3xTmXPVo8ZFYq6kFw%3D%3D&u2=Lx4NlPZ5KaPEmWyT&width=400',
        shopName: 'Tennoji Spa & Wellness',
        shopAddress: '大阪府大阪市天王寺区悲田院町10-48',
        shopCategory: '美容・健康',
        shopDescription: '天王寺のリラクゼーションスパ',
      ),
    ];
    _saveToStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final staffJson = prefs.getString('staff_list');
      final tipsJson = prefs.getString('tip_histories');
      final shopJson = prefs.getString('shop_list');
      _currentStaffId = prefs.getString('current_staff_id');

      if (staffJson != null) {
        final List<dynamic> decoded = json.decode(staffJson);
        _staffList = decoded.map((m) => StaffModel.fromMap(m)).toList();
      }
      if (tipsJson != null) {
        final List<dynamic> decoded = json.decode(tipsJson);
        _tipHistories = decoded.map((m) => TipHistory.fromMap(m)).toList();
      }
      if (shopJson != null) {
        final List<dynamic> decoded = json.decode(shopJson);
        _shopList = decoded.map((m) => ShopModel.fromMap(m)).toList();
      }
    } catch (e) {
      debugPrint('Storage load error: $e');
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final staffJson =
          json.encode(_staffList.map((s) => s.toMap()).toList());
      final tipsJson =
          json.encode(_tipHistories.map((t) => t.toMap()).toList());
      final shopJson =
          json.encode(_shopList.map((s) => s.toMap()).toList());
      await prefs.setString('staff_list', staffJson);
      await prefs.setString('tip_histories', tipsJson);
      await prefs.setString('shop_list', shopJson);
      if (_currentStaffId != null) {
        await prefs.setString('current_staff_id', _currentStaffId!);
      } else {
        await prefs.remove('current_staff_id');
      }
    } catch (e) {
      debugPrint('Storage save error: $e');
    }
  }

  // ── 店舗登録 ───────────────────────────────────────
  Future<String> registerShop({
    required String name,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required String category,
    String? shopImagePath,
    String? qrCodeImagePath,
    String? qrCodeUrl,
    String? contactInfo,
  }) async {
    final uuid = const Uuid();
    final shopCode = _generateShopCode();

    final newShop = ShopModel(
      id: uuid.v4(),
      name: name,
      description: description,
      address: address,
      latitude: latitude,
      longitude: longitude,
      shopImagePath: shopImagePath,
      qrCodeUrl: qrCodeUrl,
      qrCodeImagePath: qrCodeImagePath,
      category: category,
      status: ShopStatus.active,
      registeredAt: DateTime.now(),
      shopCode: shopCode,
      contactInfo: contactInfo,
    );

    _shopList.add(newShop);
    await _saveToStorage();
    notifyListeners();
    return shopCode;
  }

  // 店舗承認（管理者）
  Future<void> approveShop(String shopId) async {
    final idx = _shopList.indexWhere((s) => s.id == shopId);
    if (idx >= 0) {
      _shopList[idx] = _shopList[idx].copyWith(status: ShopStatus.active);
      await _saveToStorage();
      notifyListeners();
    }
  }

  // 店舗コード生成
  String _generateShopCode() {
    final random = Random();
    final number = random.nextInt(9000) + 1000;
    return 'SH$number';
  }

  // ── デモ店舗データ ─────────────────────────────────
  void _loadSampleShops() {
    final now = DateTime.now();
    _shopList = [
      // ===== 東京エリア =====
      ShopModel(
        id: 'demo_shop_tokyo_001',
        name: 'Bar Neon 渋谷',
        description: '渋谷道玄坂の隠れ家バー。オリジナルカクテルが自慢。',
        address: '渋谷区 道玄坂エリア',
        latitude: 35.6591,
        longitude: 139.6989,
        category: '飲食業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 90)),
        shopCode: 'SH001',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=ArV4cmScHJwmvpqMFinzC0Cx32OzQmkL3djN4Q8zw1OV4G07VUXRx2%2Fnz3g1%2BnUYhgn%2FQxT%2BjFQ7uIXzHjlVgszozm6V5gaH7pYbC34fUudMA%2B5jZhqEc39m%2FYa%2BM1j4kaG6GCWFEPmbk9PcmJmGlmx8iBAW%2F8hNfA%3D%3D&u2=Bs9pP2IHuNsdeVXB&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop001',
        staffIds: ['demo_tokyo_001'],
      ),
      ShopModel(
        id: 'demo_shop_tokyo_002',
        name: 'Club Prism 新宿',
        description: '新宿歌舞伎町のナイトクラブ。週末は特別DJイベント開催。',
        address: '新宿区 歌舞伎町エリア',
        latitude: 35.6951,
        longitude: 139.7038,
        category: 'エンターテインメント',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 60)),
        shopCode: 'SH002',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=IY%2B7pCRSTdlUIvuBtxXC4%2FdElgCigGG4KXHq5qBlABc%2BW3q1Esc9i1txPUNFwooZlLiW8d11nssm6yF1YrFUSJSsIQw37r2Tav5xCeOfFCQo3w%3D%3D&u2=eM%2BmLMe3Qohu9iO%2F&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop002',
        staffIds: ['demo_tokyo_002'],
      ),
      ShopModel(
        id: 'demo_shop_tokyo_003',
        name: 'Lounge Stella 六本木',
        description: '六本木の高級ラウンジ。VIPルーム完備。落ち着いた雰囲気。',
        address: '港区 六本木エリア',
        latitude: 35.6619,
        longitude: 139.7308,
        category: 'サービス業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 45)),
        shopCode: 'SH003',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=Ro4eniC03kkFQm2uAcTSDfgGNEcijBhrJWyL%2FOoiGTn67Tnp7bYNVU8tkawit1lmRZwsF%2BvsyhEtvh612WnQWwswxJThF96QMqoEztDxlm8EApDpupM4LBjLG%2FQapyvTB2qsu8hmb2nlG14JmgRG2QJrNesw95VhTFnFdj3e%2BYRLIV4%3D&u2=UYFaJnRaMFJX3T5%2F&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop003',
        staffIds: ['demo_tokyo_003'],
      ),
      ShopModel(
        id: 'demo_shop_tokyo_004',
        name: '和風居酒屋 浅草',
        description: '浅草の老舗居酒屋。旬の食材と地酒が楽しめます。',
        address: '台東区 浅草エリア',
        latitude: 35.7135,
        longitude: 139.7952,
        category: '飲食業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 120)),
        shopCode: 'SH004',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=r0JWr9VCMQi27IO8E0zmr%2FtmF17wh4Rq7B1URg8k8yGoxsSxxqpPEyw4r9nl%2Fh%2Fk6nIJlpd7C3T8PGjUNBbtmnrbKl9FYjrplqbV1nzzQGYM54wOTK94G1aDWZGscDRQEpnf%2F6%2FA8ZOWEGfccSJhSU0BE1kNkoUtaA%3D%3D&u2=c4BadwLymPLw7dxX&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop004',
        staffIds: ['demo_tokyo_004'],
      ),
      ShopModel(
        id: 'demo_shop_tokyo_005',
        name: 'Seaside Cafe お台場',
        description: 'お台場のオーシャンビューカフェ。夕日が絶景のスポット。',
        address: '江東区 お台場エリア',
        latitude: 35.6274,
        longitude: 139.7762,
        category: 'サービス業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 30)),
        shopCode: 'SH005',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=FRJz54UQo6y77EwGGm21q%2B96xEhjJZMj4Xqje9EJz%2F7fANptJiC8DIBaGbF7iMgWxuvvUQ9jDn3pQysD%2F6AXwRnc0AUfnqIghxa%2BjS31ocM9mfWEAj913G8oZlYui%2BQ6JxlaLjq4mT1YsaZkTUSk3mHkbJWpRNeSWg%3D%3D&u2=wED%2BFTp%2FZOq4Ne3Q&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop005',
        staffIds: ['demo_tokyo_005'],
      ),
      // ===== 大阪エリア =====
      ShopModel(
        id: 'demo_shop_osaka_001',
        name: '道頓堀バル',
        description: '道頓堀の賑やかなスペインバル。タパスと生ビールが人気。',
        address: '大阪市 道頓堀エリア',
        latitude: 34.6681,
        longitude: 135.5016,
        category: '飲食業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 80)),
        shopCode: 'SH006',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=BJfWJwQ90oRDi%2FH926zjrkgamuia0CZZ8HP78BFgNRvgeWmz%2Fzpf2spvcYuHR4dCfixC013mZqVfzcnKsH8PjxR8VKf4rsgOI%2Fj0S2ZRxhvNyZfUt6pRKU1SPcNEthCngRnelvlwOf%2Fsg%2BsCBLdTdmS8N7R%2B7sLluw%3D%3D&u2=diIhYkrHyReuIReW&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop006',
        staffIds: ['demo_osaka_001'],
      ),
      ShopModel(
        id: 'demo_shop_osaka_002',
        name: 'Beauty Salon 心斎橋',
        description: '心斎橋の人気サロン。最新トレンドのヘアスタイルを提案。',
        address: '大阪市 心斎橋エリア',
        latitude: 34.6732,
        longitude: 135.5025,
        category: 'サービス業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 50)),
        shopCode: 'SH007',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=fI3Q%2FQtp%2F9%2F%2Fs1o%2BGQFEmtsDZATHnzqrRUYGz7jQVV1mO9zLzkVAZkH2jCjk2CfQLoQMJOeJMOLDu%2BDJ50UphMkku1I8iHXEtL7cxg5upd%2BgzM5fDuJu1eqz4v6uAZzwZCvmbRW3eO0a5glbTqdnSOxzcC%2FN9Edtpw%3D%3D&u2=L%2FRmQe%2BLQj5KBvOb&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop007',
        staffIds: ['demo_osaka_002'],
      ),
      ShopModel(
        id: 'demo_shop_osaka_003',
        name: 'Live House 梅田',
        description: '梅田のライブハウス。毎晩生演奏が楽しめるエンタメスポット。',
        address: '大阪市 梅田エリア',
        latitude: 34.7018,
        longitude: 135.4963,
        category: 'エンターテインメント',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 70)),
        shopCode: 'SH008',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=Q6A%2BKCxAN%2B5BcUJMGGRqybhV0D9d9KfNOHOIYLaTDMHHuzJZ7MJ2uH8ohX2jstNyN81ox7e0AOyGi9UpGhuuoUBVatr4Bi%2Fd4vkRH5dI%2Bg%3D%3D&u2=qFPLzf7ezTO9mM2k&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop008',
        staffIds: ['demo_osaka_003'],
      ),
      ShopModel(
        id: 'demo_shop_osaka_004',
        name: '難波食堂',
        description: '難波の大衆食堂。大阪名物たこ焼き・お好み焼きが自慢。',
        address: '大阪市 難波エリア',
        latitude: 34.6651,
        longitude: 135.5018,
        category: '飲食業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 100)),
        shopCode: 'SH009',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=KvWGm%2FWVpyPqRwShgO5BuLQAgoF3ZeHja2Zf%2FrYMviCmKvsPsluUhRfR%2FK6y1OuabTsRCYv4Z4Bz48UzH9vA7FQEZ7y5a1WgCKPlWytTJ91f58lGc9ZPvyIe5QNQhdWU1dVVpomU6Ih2tfmv9GMyvnseVShJXXJhhw%3D%3D&u2=Nmelc85Se3dAcGLG&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop009',
        staffIds: ['demo_osaka_004'],
      ),
      ShopModel(
        id: 'demo_shop_osaka_005',
        name: 'Spa & Relax 天王寺',
        description: '天王寺の癒しスパ。マッサージ・岩盤浴・リラクゼーション。',
        address: '大阪市 天王寺エリア',
        latitude: 34.6476,
        longitude: 135.5145,
        category: 'サービス業',
        status: ShopStatus.active,
        registeredAt: now.subtract(const Duration(days: 40)),
        shopCode: 'SH010',
        shopImageUrl: 'https://sspark.genspark.ai/cfimages?u1=5OQJD4zLnL%2FPz8mdbACS%2FsBzQx44jWb3B2gbKMTxo5PMqT1ZZ%2BmfGzae579Pt%2BefydMYlXAZJkibOd2sT7AvuYUYcBbbWRWpQ2X6BtgbBH2GUdeb0hVtXiEvKAr5ncAwVwDNqTwPzBmVoQDiQ3xTmXPVo8ZFYq6kFw%3D%3D&u2=Lx4NlPZ5KaPEmWyT&width=400',
        qrCodeUrl: 'https://qr.paypay.ne.jp/p2p01_shop010',
        staffIds: ['demo_osaka_005'],
      ),
    ];
  }

  // スタッフ新規登録
  Future<String> registerStaff({
    required String nickname,
    required String workLocation,
    required double latitude,
    required double longitude,
    required String jobCategory,
    String gender = 'その他',
    String? faceImagePath,
    String? faceImageUrl,
    String? qrCodeImagePath,
    String? qrCodeUrl,
    // 店舗情報（必須）
    required String shopName,
    required String shopAddress,
    required String shopCategory,
    String? shopDescription,
    String? shopImageUrl,
    String? shopContact,
  }) async {
    final uuid = const Uuid();
    final staffCode = _generateStaffCode();

    final newStaff = StaffModel(
      id: uuid.v4(),
      nickname: nickname,
      workLocation: workLocation,
      latitude: latitude,
      longitude: longitude,
      faceImagePath: faceImagePath,
      faceImageUrl: faceImageUrl,
      qrCodeImagePath: qrCodeImagePath,
      qrCodeUrl: qrCodeUrl,
      jobCategory: jobCategory,
      gender: gender,
      status: StaffStatus.active, // 即時公開
      registeredAt: DateTime.now(),
      staffCode: staffCode,
      shopName: shopName,
      shopAddress: shopAddress,
      shopCategory: shopCategory,
      shopDescription: shopDescription,
      shopImageUrl: shopImageUrl,
      shopContact: shopContact,
    );

    _staffList.add(newStaff);
    await _saveToStorage();
    notifyListeners();
    return staffCode;
  }

  // スタッフログイン（スタッフコードで）
  Future<bool> staffLogin(String staffCode) async {
    try {
      final staff = _staffList.firstWhere(
        (s) => s.staffCode == staffCode,
      );
      _currentStaffId = staff.id;
      await _saveToStorage();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // スタッフログイン（メールアドレスとパスワードで）
  Future<bool> staffLoginWithEmail(String email, String password) async {
    try {
      // 簡易的なパスワードハッシュチェック（本番環境では適切な暗号化を使用）
      final staff = _staffList.firstWhere(
        (s) => s.email == email && s.passwordHash == password,
      );
      _currentStaffId = staff.id;
      await _saveToStorage();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void staffLogout() {
    _currentStaffId = null;
    _saveToStorage();
    notifyListeners();
  }

  // 管理者モード切替
  Future<bool> adminLogin(String password) async {
    // デモ用パスワード
    if (password == 'admin1234') {
      _isAdminMode = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void adminLogout() {
    _isAdminMode = false;
    notifyListeners();
  }

  // スタッフ情報更新
  Future<void> updateStaff(StaffModel updated) async {
    final idx = _staffList.indexWhere((s) => s.id == updated.id);
    if (idx >= 0) {
      _staffList[idx] = updated;
      await _saveToStorage();
      notifyListeners();
    }
  }

  // スタッフ承認（管理者）
  Future<void> approveStaff(String staffId) async {
    final idx = _staffList.indexWhere((s) => s.id == staffId);
    if (idx >= 0) {
      _staffList[idx] = _staffList[idx].copyWith(status: StaffStatus.active);
      await _saveToStorage();
      notifyListeners();
    }
  }

  // チップ受取履歴を追加
  Future<void> addTipHistory({
    required String staffId,
    required int amount,
    String? receiptImagePath,
    String? receiptImageBase64,
  }) async {
    final uuid = const Uuid();
    final history = TipHistory(
      id: uuid.v4(),
      staffId: staffId,
      amount: amount,
      receivedAt: DateTime.now(),
      receiptImagePath: receiptImageBase64 ?? receiptImagePath,
    );
    _tipHistories.add(history);

    // スタッフの累計金額は運営確認後に追加するため、ここでは追加しない
    // 運営確認時に confirmTipHistory で加算する

    await _saveToStorage();
    notifyListeners();
  }

  // チップ受取履歴を確認（運営）
  Future<void> confirmTipHistory(String historyId) async {
    final idx = _tipHistories.indexWhere((h) => h.id == historyId);
    if (idx >= 0 && !_tipHistories[idx].isConfirmed) {
      final history = _tipHistories[idx];
      
      // 履歴を確認済みにする
      _tipHistories[idx] = TipHistory(
        id: history.id,
        staffId: history.staffId,
        amount: history.amount,
        receivedAt: history.receivedAt,
        receiptImagePath: history.receiptImagePath,
        isConfirmed: true,
      );

      // スタッフの累計金額を更新
      final staffIdx = _staffList.indexWhere((s) => s.id == history.staffId);
      if (staffIdx >= 0) {
        _staffList[staffIdx] = _staffList[staffIdx].copyWith(
          totalTips: _staffList[staffIdx].totalTips + history.amount,
        );
      }

      await _saveToStorage();
      notifyListeners();
    }
  }

  // 特定スタッフの履歴取得
  List<TipHistory> getStaffTipHistories(String staffId) {
    return _tipHistories
        .where((t) => t.staffId == staffId)
        .toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
  }

  // スタッフコード生成
  String _generateStaffCode() {
    final random = Random();
    final number = random.nextInt(9000) + 1000;
    return 'SS$number';
  }

  // 未確認チップ一覧（管理者用）
  List<TipHistory> get unconfirmedTips =>
      _tipHistories.where((t) => !t.isConfirmed).toList();
}
