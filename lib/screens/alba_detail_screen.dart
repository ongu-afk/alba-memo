import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alba.dart';
import '../models/record.dart';
import '../providers/record_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/decor/decor_mode_layer.dart';
import 'add_record_screen.dart';
import 'record_detail_screen.dart';

class AlbaDetailScreen extends StatefulWidget {
  const AlbaDetailScreen({super.key, required this.alba});

  final Alba alba;

  @override
  State<AlbaDetailScreen> createState() => _AlbaDetailScreenState();
}

class _AlbaDetailScreenState extends State<AlbaDetailScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  static const List<String> _categories = ['전체', '음료', '청소', '규칙'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<RecordProvider>();
      p.setCategory('전체');
      p.setSearchQuery('');
      p.loadRecords(widget.alba.id);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    const coverHeight = 210.0;
    final contentTop = topInset + coverHeight;

    return Scaffold(
      body: DecorModeLayer(
        screenId: widget.alba.id,
        topOffset: contentTop,
        fabTooltip: '새 기록 추가',
        onFabTap: () => _openAddRecord(context),
        child: CustomScrollView(
          slivers: [
            _buildCoverSliver(),
            SliverToBoxAdapter(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  // ── 커버 이미지 슬리버
  SliverAppBar _buildCoverSliver() {
    return SliverAppBar(
      expandedHeight: 210,
      pinned: false,
      stretch: true,
      backgroundColor: AppColors.background,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: _CircleBtn(
          icon: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _CircleBtn(icon: Icons.more_horiz, onTap: () {}),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // 커버 사진 or 플레이스홀더
            widget.alba.coverPhoto != null
                ? Image.file(
                    File(widget.alba.coverPhoto!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _coverPlaceholder(),
                  )
                : _coverPlaceholder(),
            // 하단 그라데이션 오버레이
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // 알바 이름 + 메타
            Positioned(
              bottom: 14,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.alba.name,
                    style: AppTheme.batang(fontSize: 24),
                  ),
                  Text(
                    '${widget.alba.startDateShort} 현재 · 기록 ${widget.alba.recordCount}개',
                    style: AppTheme.dodum(
                      fontSize: 11,
                      color: AppColors.navy.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4D5DA), Color(0xFFFFE5A0)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📷', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 6),
          Text('알바 대표 사진', style: AppTheme.batang(fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            '탭하여 변경',
            style: AppTheme.dodum(
              fontSize: 10,
              color: AppColors.navy.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }

  // ── 컨텐츠 영역
  Widget _buildContent() {
    return Consumer<RecordProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBox(provider),
              const SizedBox(height: 12),
              _buildCategoryTabs(provider),
              const SizedBox(height: 12),
              provider.loading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          color: AppColors.navy,
                        ),
                      ),
                    )
                  : provider.records.isEmpty
                      ? _buildEmptyRecords()
                      : _buildPhotoGrid(provider.records),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBox(RecordProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.navy, width: 2),
      ),
      child: Row(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (q) {
                provider.setSearchQuery(q);
                provider.loadRecords(widget.alba.id);
              },
              style: AppTheme.dodum(fontSize: 12),
              decoration: InputDecoration(
                hintText: '딸기라떼 만드는 법...',
                hintStyle: AppTheme.dodum(
                  fontSize: 12,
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
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(RecordProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final active = provider.selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () {
                provider.setCategory(cat);
                provider.loadRecords(widget.alba.id);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? AppColors.navy : AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: AppColors.navy, width: 1.5),
                ),
                child: Text(
                  cat,
                  style: AppTheme.dodum(
                    fontSize: 11,
                    color: active ? AppColors.background : AppColors.navy,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPhotoGrid(List<Record> records) {
    // 플레이스홀더 그라데이션 목록 (시안과 동일)
    const List<List<Color>> gradients = [
      [Color(0xFFFFE5A0), Color(0xFFF4B5C0)],
      [Color(0xFFC9E4DE), Color(0xFFA8D8C7)],
      [Color(0xFFF4B5C0), Color(0xFFE89AAA)],
      [Color(0xFFF5D547), Color(0xFFFFE5A0)],
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: records.length,
      itemBuilder: (context, i) {
        final record = records[i];
        final grad = gradients[i % gradients.length];
        return GestureDetector(
          onTap: () => _openRecordDetail(context, record),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                record.photo != null
                    ? Image.file(
                        File(record.photo!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _gridPlaceholder(grad),
                      )
                    : _gridPlaceholder(grad),
                // 하단 그라데이션
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.75),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: Text(
                    record.title,
                    style: AppTheme.batang(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _gridPlaceholder(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }

  Widget _buildEmptyRecords() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const Text('📷', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 10),
            Text('아직 기록이 없어요', style: AppTheme.batang(fontSize: 14)),
            const SizedBox(height: 4),
            Text(
              '+ 버튼으로 첫 기록을 남겨보세요!',
              style: AppTheme.dodum(
                fontSize: 12,
                color: AppColors.navy.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddRecord(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddRecordScreen(albaId: widget.alba.id),
      ),
    ).then((_) => context.read<RecordProvider>().loadRecords(widget.alba.id));
  }

  void _openRecordDetail(BuildContext context, Record record) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecordDetailScreen(record: record)),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: AppColors.navy),
      ),
    );
  }
}

