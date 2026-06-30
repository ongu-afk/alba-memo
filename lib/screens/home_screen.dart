import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alba.dart';
import '../providers/alba_provider.dart';
import '../providers/sticker_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/decor/decor_mode_layer.dart';
import 'add_alba_screen.dart';
import 'alba_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlbaProvider>().loadAlbas();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('[HomeScreen] build');
    return Scaffold(
      body: SafeArea(
        child: DecorModeLayer(
          screenId: kHomeScreenId,
          fabTooltip: '새 알바 추가',
          onFabTap: () => _openAddAlba(context),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<AlbaProvider>(
      builder: (context, provider, _) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(provider)),
            if (provider.loading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.navy),
                ),
              )
            else if (provider.albas.isEmpty)
              SliverFillRemaining(child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final alba = provider.albas[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AlbaCard(
                          alba: alba,
                          onTap: () => _openDetail(context, alba),
                          onLongPress: () => _confirmDeleteAlba(context, alba),
                        ),
                      );
                    },
                    childCount: provider.albas.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(AlbaProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '내 알바\n기록장',
            style: AppTheme.batang(fontSize: 28, height: 1.2),
          ),
          const SizedBox(height: 4),
          Text(
            '오늘도 차곡차곡 모아봐요',
            style: AppTheme.dodum(
              fontSize: 12,
              color: AppColors.navy.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 16),
          _SearchBox(
            controller: _searchCtrl,
            onChanged: provider.setSearchQuery,
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('전체 알바', style: AppTheme.batang(fontSize: 13)),
              Text(
                '${provider.albas.length}개',
                style: AppTheme.dodum(
                  fontSize: 11,
                  color: AppColors.navy.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📝', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('아직 알바가 없어요', style: AppTheme.batang(fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            '+ 버튼을 눌러 첫 알바를 추가해 보세요!',
            style: AppTheme.dodum(
              fontSize: 12,
              color: AppColors.navy.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddAlba(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddAlbaScreen()),
    );
  }

  void _openDetail(BuildContext context, Alba alba) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AlbaDetailScreen(alba: alba)),
    );
  }

  Future<void> _confirmDeleteAlba(BuildContext context, Alba alba) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !context.mounted) return;

    await context.read<AlbaProvider>().deleteAlba(alba.id);
  }
}

class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.navy, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: AppColors.navy),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: (v) {
                widget.onChanged(v);
                setState(() {});
              },
              style: AppTheme.dodum(fontSize: 13),
              decoration: InputDecoration(
                hintText: '알바 검색...',
                hintStyle: AppTheme.dodum(
                  fontSize: 13,
                  color: AppColors.navy.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          if (widget.controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                widget.controller.clear();
                widget.onChanged('');
                setState(() {});
              },
              child: const Icon(Icons.close, size: 16, color: AppColors.navy),
            ),
        ],
      ),
    );
  }
}

class _AlbaCard extends StatelessWidget {
  const _AlbaCard({
    required this.alba,
    this.onTap,
    this.onLongPress,
  });

  final Alba alba;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final Color bg = alba.color;
    final Color fg = AppColors.onColor(bg);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: alba.coverPhoto != null
                  ? Image.file(
                      File(alba.coverPhoto!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _thumbPlaceholder(fg),
                    )
                  : _thumbPlaceholder(fg),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alba.name,
                    style: AppTheme.batang(fontSize: 15, color: fg),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '기록 ${alba.recordCount}개 · ${alba.startDateShort}',
                    style: AppTheme.dodum(
                      fontSize: 10,
                      color: fg.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: fg),
          ],
        ),
      ),
    );
  }

  Widget _thumbPlaceholder(Color fg) {
    return Center(
      child: Text('사진', style: AppTheme.batang(fontSize: 11, color: fg)),
    );
  }
}
