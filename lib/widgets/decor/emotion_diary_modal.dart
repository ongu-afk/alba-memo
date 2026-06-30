import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/sticker_memory.dart';
import '../../models/sticker_model.dart';
import '../../providers/memory_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// 감정 일기 모달을 연다.
Future<void> showEmotionDiaryModal(
  BuildContext context, {
  required StickerModel sticker,
  StickerMemory? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _EmotionDiarySheet(
      sticker: sticker,
      existing: existing,
    ),
  );
}

class _EmotionDiarySheet extends StatefulWidget {
  const _EmotionDiarySheet({
    required this.sticker,
    this.existing,
  });

  final StickerModel sticker;
  final StickerMemory? existing;

  @override
  State<_EmotionDiarySheet> createState() => _EmotionDiarySheetState();
}

class _EmotionDiarySheetState extends State<_EmotionDiarySheet> {
  late bool _viewMode;
  late String _selectedEmotion;
  late TextEditingController _memoCtrl;
  File? _photoFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _viewMode = widget.existing != null;
    _selectedEmotion =
        widget.existing?.emotion ?? EmotionOptions.all.first;
    _memoCtrl = TextEditingController(text: widget.existing?.memo ?? '');
  }

  @override
  void dispose() {
    _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 70,
    );
    if (file != null) {
      final picked = File(file.path);
      debugPrint(
        '[EmotionDiary] 사진 크기: ${(picked.lengthSync() / 1024).toStringAsFixed(1)} KB',
      );
      setState(() => _photoFile = picked);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    debugPrint('[EmotionDiary] 저장 시작 '
        'stickerId=${widget.sticker.id}, screenId=${widget.sticker.screenId}, '
        'emotion=$_selectedEmotion, hasPhoto=${_photoFile != null}');
    try {
      await context.read<MemoryProvider>().saveMemory(
            stickerId: widget.sticker.id,
            screenId: widget.sticker.screenId,
            emotion: _selectedEmotion,
            memo: _memoCtrl.text.trim(),
            photoFile: _photoFile,
            existing: widget.existing,
          );
      debugPrint('[EmotionDiary] 저장 성공');
      if (mounted) Navigator.pop(context);
    } catch (e, st) {
      debugPrint('[EmotionDiary] 저장 실패: $e');
      debugPrint('[EmotionDiary] stackTrace: $st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '저장에 실패했어요. 다시 시도해 주세요.',
              style: AppTheme.dodum(fontSize: 13, color: AppColors.background),
            ),
            backgroundColor: AppColors.navy,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.navy, width: 2),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: _viewMode ? _buildView() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildView() {
    final memory = widget.existing!;
    final dateStr = DateFormat('yyyy.MM.dd').format(memory.createdAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('오늘의 기억', style: AppTheme.batang(fontSize: 20)),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: AppColors.navy),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(memory.emotion, style: const TextStyle(fontSize: 48)),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            dateStr,
            style: AppTheme.dodum(
              fontSize: 12,
              color: AppColors.navy.withValues(alpha: 0.6),
            ),
          ),
        ),
        if (memory.photoUrl != null) ...[
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              memory.photoUrl!,
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _photoError(),
            ),
          ),
        ],
        if (memory.memo.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.navy, width: 2),
            ),
            child: Text(
              memory.memo,
              style: AppTheme.dodum(fontSize: 13, height: 1.6),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Center(
          child: GestureDetector(
            onTap: () => setState(() => _viewMode = false),
            child: Text(
              '수정하기',
              style: AppTheme.dodum(
                fontSize: 12,
                color: AppColors.navy.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    final dateStr = DateFormat('yyyy.MM.dd').format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('오늘의 기억', style: AppTheme.batang(fontSize: 20)),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: AppColors.navy),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 감정 선택
        Text('오늘 기분은?', style: AppTheme.batang(fontSize: 12)),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: EmotionOptions.all.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final emoji = EmotionOptions.all[i];
              final selected = _selectedEmotion == emoji;
              return GestureDetector(
                onTap: () => setState(() => _selectedEmotion = emoji),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.pink : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.navy,
                      width: selected ? 2 : 1.5,
                    ),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // 사진 업로드
        Text('사진 (선택)', style: AppTheme.batang(fontSize: 12)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickPhoto,
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.navy, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: _photoFile != null
                ? Image.file(_photoFile!, fit: BoxFit.cover)
                : widget.existing?.photoUrl != null && _photoFile == null
                    ? Image.network(
                        widget.existing!.photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _photoPlaceholder(),
                      )
                    : _photoPlaceholder(),
          ),
        ),
        const SizedBox(height: 16),

        // 메모
        Text('메모', style: AppTheme.batang(fontSize: 12)),
        const SizedBox(height: 8),
        TextField(
          controller: _memoCtrl,
          maxLength: 100,
          maxLines: 3,
          style: AppTheme.dodum(fontSize: 13),
          decoration: InputDecoration(
            hintText: '오늘 있었던 일을 적어봐요',
            hintStyle: AppTheme.dodum(
              fontSize: 13,
              color: AppColors.navy.withValues(alpha: 0.5),
            ),
            counterStyle: AppTheme.dodum(
              fontSize: 10,
              color: AppColors.navy.withValues(alpha: 0.5),
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.navy, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.navy, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.navy, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          dateStr,
          style: AppTheme.dodum(
            fontSize: 11,
            color: AppColors.navy.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 20),

        // 저장 버튼
        GestureDetector(
          onTap: _saving ? null : _save,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.navyShadow,
                  offset: Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.background,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    '저장하기',
                    style: AppTheme.batang(
                      fontSize: 14,
                      color: AppColors.background,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _photoPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('📷', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          '탭하여 사진 추가',
          style: AppTheme.dodum(
            fontSize: 11,
            color: AppColors.navy.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _photoError() {
    return Container(
      height: 160,
      color: AppColors.background,
      alignment: Alignment.center,
      child: Text(
        '사진을 불러올 수 없어요',
        style: AppTheme.dodum(fontSize: 12),
      ),
    );
  }
}
