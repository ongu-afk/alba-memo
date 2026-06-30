import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

const _uuid = Uuid();

/// 갤러리/카메라 선택 바텀시트.
void showPhotoSourcePickerSheet(
  BuildContext context, {
  required void Function(ImageSource source) onSourceSelected,
  String logTag = 'PhotoPicker',
}) {
  print('[$logTag] showPhotoSourcePickerSheet');
  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppColors.navy),
            title: Text('카메라로 촬영', style: AppTheme.dodum(fontSize: 14)),
            onTap: () {
              print('[Tap] 감지됨 ($logTag · 카메라)');
              Navigator.pop(sheetContext);
              onSourceSelected(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppColors.navy),
            title: Text('갤러리에서 선택', style: AppTheme.dodum(fontSize: 14)),
            onTap: () {
              print('[Tap] 감지됨 ($logTag · 갤러리)');
              Navigator.pop(sheetContext);
              onSourceSelected(ImageSource.gallery);
            },
          ),
        ],
      ),
    ),
  );
}

/// 이미지를 선택해 앱 내부 저장소에 복사하고 경로를 반환한다.
Future<String?> pickAndSaveImage({
  required ImageSource source,
  required String storageSubDir,
  String logTag = 'PhotoPicker',
}) async {
  print('[$logTag] pickAndSaveImage source=$source');
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: source,
    maxWidth: 1280,
    maxHeight: 1280,
    imageQuality: 70,
  );
  if (file == null) {
    print('[$logTag] 사진 선택 취소됨');
    return null;
  }

  final dir = await getApplicationDocumentsDirectory();
  final filename = '${_uuid.v4()}${p.extension(file.path)}';
  final dest = File(p.join(dir.path, storageSubDir, filename));
  await dest.parent.create(recursive: true);
  await file.saveTo(dest.path);

  print(
    '[$logTag] 사진 저장 완료 '
    '${(dest.lengthSync() / 1024).toStringAsFixed(1)} KB → ${dest.path}',
  );
  return dest.path;
}
