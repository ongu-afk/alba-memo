import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/alba.dart';
import '../providers/alba_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class AddAlbaScreen extends StatefulWidget {
  const AddAlbaScreen({super.key});

  @override
  State<AddAlbaScreen> createState() => _AddAlbaScreenState();
}

class _AddAlbaScreenState extends State<AddAlbaScreen> {
  static const _uuid = Uuid();

  final _nameCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _memoCtrl = TextEditingController();

  String? _coverPath;
  int _selectedColorIndex = 0;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dateCtrl.dispose();
    _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final filename = '${_uuid.v4()}${p.extension(file.path)}';
    final dest = File(p.join(dir.path, 'covers', filename));
    await dest.parent.create(recursive: true);
    await file.saveTo(dest.path);

    setState(() => _coverPath = dest.path);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('알바 이름을 입력해 주세요.',
              style: AppTheme.dodum(
                  fontSize: 13, color: AppColors.background)),
          backgroundColor: AppColors.navy,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await context.read<AlbaProvider>().addAlba(
          name: _nameCtrl.text.trim(),
          coverPhoto: _coverPath,
          startDate: _dateCtrl.text.trim().isEmpty
              ? _todayString()
              : _dateCtrl.text.trim(),
          themeColor:
              AppColors.themeChoices[_selectedColorIndex].value,
        );
    if (mounted) Navigator.pop(context);
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}.${now.month.toString().padLeft(2, '0')}.${now.day.toString().padLeft(2, '0')}';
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
                  Row(children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color:
                                  AppColors.navy.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(Icons.arrow_back,
                            size: 18, color: AppColors.navy),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text('새 알바 추가', style: AppTheme.batang(fontSize: 22)),
                  const SizedBox(height: 16),

                  // 커버 사진
                  _CoverUpload(
                    path: _coverPath,
                    onTap: _pickCover,
                  ),
                  const SizedBox(height: 16),

                  // 알바 이름
                  Text('알바 이름', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _nameCtrl,
                    style: AppTheme.dodum(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '예) 스타벅스',
                      hintStyle: AppTheme.dodum(
                          fontSize: 12,
                          color: AppColors.navy.withValues(alpha: 0.5)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 시작 날짜
                  Text('시작 날짜', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _dateCtrl,
                    style: AppTheme.dodum(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '2024.03.15',
                      hintStyle: AppTheme.dodum(
                          fontSize: 12,
                          color: AppColors.navy.withValues(alpha: 0.5)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 테마 색상
                  Text('테마 색상', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(
                      AppColors.themeChoices.length,
                      (i) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedColorIndex = i),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.themeChoices[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.white, width: 3),
                              boxShadow: _selectedColorIndex == i
                                  ? [
                                      BoxShadow(
                                        color: AppColors.navy
                                            .withValues(alpha: 0.6),
                                        spreadRadius: 2,
                                        blurRadius: 0,
                                      )
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 메모
                  Text('메모 (선택)', style: AppTheme.batang(fontSize: 12)),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _memoCtrl,
                    maxLines: 3,
                    style: AppTheme.dodum(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '이 알바 한 줄 소개...',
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
                  : _SaveButton(
                      label: '알바 추가하기', onTap: _save),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverUpload extends StatelessWidget {
  const _CoverUpload({required this.path, required this.onTap});

  final String? path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.pink, Color(0xFFFFE5A0)],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: path != null
            ? Image.file(File(path!), fit: BoxFit.cover)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                        child:
                            Text('📷', style: TextStyle(fontSize: 20))),
                  ),
                  const SizedBox(height: 8),
                  Text('대표 사진', style: AppTheme.batang(fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    '알바 커버 이미지',
                    style: AppTheme.dodum(
                      fontSize: 10,
                      color: AppColors.navy.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.label, required this.onTap});

  final String label;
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
          label,
          style: AppTheme.batang(
            fontSize: 14,
            color: AppColors.background,
          ),
        ),
      ),
    );
  }
}
