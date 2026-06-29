import 'dart:io';

import 'package:flutter/material.dart';

import '../models/record.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.record});

  final Record record;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildPhoto(context),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.38,
      child: Stack(
        fit: StackFit.expand,
        children: [
          record.photo != null
              ? Image.file(File(record.photo!), fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _photoPlaceholder())
              : _photoPlaceholder(),
          // 뒤로 버튼
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 14,
            child: _CircleBtn(
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
          ),
          // 더보기 버튼
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 14,
            child: _CircleBtn(icon: Icons.more_horiz, onTap: () {}),
          ),
        ],
      ),
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE5A0), Color(0xFFF4B5C0)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📷', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 6),
          Text(
            '업무 사진',
            style: AppTheme.batang(
              fontSize: 12,
              color: AppColors.navy.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목
          Text(record.title, style: AppTheme.batang(fontSize: 20)),
          const SizedBox(height: 8),
          // 태그 행
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Tag(label: record.category, color: AppColors.pink),
              _Tag(
                label: record.dateDisplay,
                color: AppColors.white,
                border: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 메모 박스
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.navy, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📝 업무 기록',
                  style: AppTheme.batang(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  record.memo.isEmpty ? '(메모 없음)' : record.memo,
                  style: AppTheme.dodum(fontSize: 12, height: 1.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, this.border = false});

  final String label;
  final Color color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: border ? Border.all(color: AppColors.navy, width: 1.5) : null,
      ),
      child: Text(
        label,
        style: AppTheme.dodum(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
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
