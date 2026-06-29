import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../providers/record_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key, required this.albaId});

  final String albaId;

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  static const _uuid = Uuid();
  static const List<String> _categories = ['음료', '청소', '규칙'];

  final _titleCtrl = TextEditingController();
  final _memoCtrl = TextEditingController();

  String _selectedCategory = '음료';
  String? _photoPath;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final filename = '${_uuid.v4()}${p.extension(file.path)}';
    final dest = File(p.join(dir.path, 'records', filename));
    await dest.parent.create(recursive: true);
    await file.saveTo(dest.path);

    setState(() => _photoPath = dest.path);
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('제목을 입력해 주세요.',
              style: AppTheme.dodum(fontSize: 13, color: AppColors.background)),
          backgroundColor: AppColors.navy,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await context.read<RecordProvider>().addRecord(
          albaId: widget.albaId,
          photo: _photoPath,
          title: _titleCtrl.text.trim(),
          category: _selectedCategory,
          memo: _memoCtrl.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 헤더
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.navy.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.arrow_back,
                              size: 18, color: AppColors.navy),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('새 기록 작성', style: AppTheme.batang(fontSize: 22)),
                  const SizedBox(height: 16),

                  // 사진 업로드
                  _PhotoUpload(
                    path: _photoPath,
                    onPick: _pickPhoto,
                  ),
                  const SizedBox(height: 16),

                  // 제목
                  Text('제목', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _titleCtrl,
                    style: AppTheme.dodum(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '예) 딸기라떼 만드는 법',
                      hintStyle: AppTheme.dodum(
                          fontSize: 12,
                          color: AppColors.navy.withValues(alpha: 0.5)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 카테고리
                  Text('카테고리', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: _categories.map((cat) {
                      final active = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.pink
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.navy, width: 1.5),
                          ),
                          child: Text(cat,
                              style: AppTheme.dodum(fontSize: 11)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // 메모
                  Text('업무 메모', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _memoCtrl,
                    maxLines: 4,
                    style: AppTheme.dodum(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '레시피, 순서, 주의사항 등...',
                      hintStyle: AppTheme.dodum(
                          fontSize: 12,
                          color: AppColors.navy.withValues(alpha: 0.5)),
                    ),
                  ),
                ],
              ),
            ),

            // 저장 버튼
            Positioned(
              bottom: 16,
              left: 20,
              right: 20,
              child: _saving
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.navy))
                  : _SaveButton(onTap: _save),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoUpload extends StatelessWidget {
  const _PhotoUpload({required this.path, required this.onPick});

  final String? path;
  final void Function(ImageSource) onPick;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        width: double.infinity,
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navy,
            width: 2.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: path != null
            ? Image.file(File(path!), fit: BoxFit.cover)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📷', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 6),
                  Text('사진 추가', style: AppTheme.batang(fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    '탭하여 촬영 또는 갤러리',
                    style: AppTheme.dodum(
                      fontSize: 10,
                      color: AppColors.navy.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.navy),
              title: Text('카메라로 촬영',
                  style: AppTheme.dodum(fontSize: 14)),
              onTap: () {
                Navigator.pop(context);
                onPick(ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: AppColors.navy),
              title: Text('갤러리에서 선택',
                  style: AppTheme.dodum(fontSize: 14)),
              onTap: () {
                Navigator.pop(context);
                onPick(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Text(
          '저장하기',
          style: AppTheme.batang(
            fontSize: 14,
            color: AppColors.background,
          ),
        ),
      ),
    );
  }
}
