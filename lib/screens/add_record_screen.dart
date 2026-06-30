import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/record_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/photo_picker_utils.dart';
import '../widgets/photo_pick_tile.dart';

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key, required this.albaId});

  final String albaId;

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  static const List<String> _categories = ['음료', '청소', '규칙'];

  final _titleCtrl = TextEditingController();
  final _memoCtrl = TextEditingController();

  String _selectedCategory = '음료';
  String? _photoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    print('[AddRecordScreen] initState');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final path = await pickAndSaveImage(
      source: source,
      storageSubDir: 'records',
      logTag: 'PhotoUpload',
    );
    if (path == null || !mounted) return;
    setState(() => _photoPath = path);
  }

  void _showPhotoPicker() {
    showPhotoSourcePickerSheet(
      context,
      logTag: 'PhotoUpload',
      onSourceSelected: _pickPhoto,
    );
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
    print('[AddRecordScreen] build');
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                                  color: AppColors.navy
                                      .withValues(alpha: 0.2)),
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

                    PhotoPickTile(
                      logTag: 'PhotoUpload',
                      height: 140,
                      imagePath: _photoPath,
                      onTap: _showPhotoPicker,
                      borderRadius: 16,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.navy,
                          width: 2.5,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      placeholder: Column(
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
                    const SizedBox(height: 16),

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
                              color:
                                  active ? AppColors.pink : AppColors.white,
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _saving
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.navy))
                  : _SaveButton(onTap: _save),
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
