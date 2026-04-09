import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../models/staff_model.dart';
import '../providers/staff_provider.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StaffProvider>(builder: (context, provider, _) {
      if (!provider.isAdminMode) {
        return _buildLoginScreen(context, provider);
      }
      return _buildAdminPanel(context, provider);
    });
  }

  Widget _buildLoginScreen(BuildContext context, StaffProvider provider) {
    return Scaffold(
      appBar: AppBar(title: const Text('運営管理')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 40),
            // ロック アイコン
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.admin_panel_settings,
                  color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              '運営管理パネル',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '管理者のみアクセスできます',
              style:
                  TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: '管理者パスワード',
                prefixIcon: Icon(Icons.lock, color: AppTheme.textSecondary),
                hintText: 'パスワードを入力',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final success = await provider
                      .adminLogin(_passwordController.text);
                  _passwordController.clear();
                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('パスワードが違います'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('管理者ログイン'),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'デモ用パスワード: admin1234',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 20),
            // デモログインボタン
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final success = await provider.adminLogin('admin1234');
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('デモ管理者としてログインしました'),
                        backgroundColor: AppTheme.successGreen,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.play_circle_outline, color: AppTheme.teal),
                label: const Text(
                  'デモ管理者でログイン',
                  style: TextStyle(color: AppTheme.teal, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.teal, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '※ ワンクリックで運営管理画面を体験できます',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminPanel(BuildContext context, StaffProvider provider) {
    final allStaff = provider.allStaffList;
    final activeStaff = allStaff.where((s) => s.status == StaffStatus.active).toList();
    final unconfirmedTips = provider.unconfirmedTips;

    return Scaffold(
      appBar: AppBar(
        title: const Text('運営管理パネル'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textSecondary),
            onPressed: () => provider.adminLogout(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.teal,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.teal,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('スタッフ管理'),
                  const SizedBox(width: 4),
                  _Badge(count: allStaff.length),
                ],
              ),
            ),
            const Tab(text: 'アクティブ一覧'),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('チップ管理'),
                  if (unconfirmedTips.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    _Badge(count: unconfirmedTips.length),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // スタッフ管理タブ（全員）
          _buildAllStaffManageTab(context, provider, allStaff),
          // アクティブスタッフ一覧
          _buildStaffListTab(context, provider, activeStaff),
          // チップ管理タブ
          _buildTipsTab(context, provider, unconfirmedTips),
        ],
      ),
    );
  }

  // ── スタッフ管理タブ（全スタッフの表示ON/OFF） ──
  Widget _buildAllStaffManageTab(
      BuildContext context, StaffProvider provider, List<StaffModel> list) {
    if (list.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, color: AppTheme.textSecondary, size: 60),
            SizedBox(height: 12),
            Text('登録スタッフはいません',
                style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) => _buildManageCard(context, provider, list[i]),
    );
  }

  Widget _buildManageCard(
      BuildContext context, StaffProvider provider, StaffModel staff) {
    final isActive = staff.status == StaffStatus.active;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: isActive
                  ? AppTheme.primaryPurple
                  : AppTheme.textSecondary,
              child: Text(
                staff.nickname.isNotEmpty
                    ? staff.nickname[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(staff.nickname,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  Text('${staff.jobCategory} · ${staff.workLocation}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text('コード: ${staff.staffCode}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // 表示/非表示トグル
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppTheme.successGreen.withValues(alpha: 0.15)
                        : AppTheme.textSecondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isActive ? '表示中' : '非表示',
                    style: TextStyle(
                        color: isActive
                            ? AppTheme.successGreen
                            : AppTheme.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 6),
                Switch(
                  value: isActive,
                  activeThumbColor: AppTheme.teal,
                  onChanged: (val) async {
                    final updated = staff.copyWith(
                      status: val ? StaffStatus.active : StaffStatus.inactive,
                    );
                    await provider.updateStaff(updated);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(val
                              ? '${staff.nickname} を地図に表示しました'
                              : '${staff.nickname} を非表示にしました'),
                          backgroundColor:
                              val ? AppTheme.successGreen : Colors.grey,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffListTab(
      BuildContext context, StaffProvider provider, List<StaffModel> list) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final staff = list[i];
        final histories = provider.getStaffTipHistories(staff.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryPurple,
              child: Text(
                staff.nickname.isNotEmpty
                    ? staff.nickname[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(staff.nickname,
                style: const TextStyle(color: AppTheme.textPrimary)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(staff.workLocation,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                Text('コード: ${staff.staffCode}',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '¥${staff.totalTips}',
                  style: const TextStyle(
                    color: AppTheme.warningAmber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${histories.length}件',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReceiptImageDialog(BuildContext context, String imageBase64) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            // 背景タップでクローズ
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black.withValues(alpha: 0.9),
              ),
            ),
            // 画像表示
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  child: Image.memory(
                    base64Decode(imageBase64.split(',')[1]),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // クローズボタン
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsTab(BuildContext context, StaffProvider provider,
      List<dynamic> unconfirmedTips) {
    if (unconfirmedTips.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long,
                color: AppTheme.textSecondary, size: 60),
            SizedBox(height: 12),
            Text('未確認のチップ申請はありません',
                style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: unconfirmedTips.length,
      itemBuilder: (_, i) {
        final tip = unconfirmedTips[i];
        final staff = provider.allStaffList
            .where((s) => s.id == tip.staffId)
            .firstOrNull;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      staff?.nickname ?? '不明なスタッフ',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '¥${tip.amount}',
                      style: const TextStyle(
                        color: AppTheme.warningAmber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '受取日時: ${tip.receivedAt.year}/${tip.receivedAt.month}/${tip.receivedAt.day}',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
                if (tip.receiptImagePath != null) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'PayPay受取履歴スクリーンショット:',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _showReceiptImageDialog(context, tip.receiptImagePath!),
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.teal),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          base64Decode(tip.receiptImagePath!.split(',')[1]),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.teal, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'タップで拡大表示',
                        style: TextStyle(color: AppTheme.teal, fontSize: 11),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await provider.confirmTipHistory(tip.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '${staff?.nickname ?? ''} への ¥${tip.amount} を確認して反映しました'),
                            backgroundColor: AppTheme.successGreen,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen),
                    child: const Text('確認して金額を反映する'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


}

class _Badge extends StatelessWidget {
  final int count;
  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.payPayRed,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count.toString(),
        style: const TextStyle(
            color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
