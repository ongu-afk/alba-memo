import 'dart:io';

import 'package:flutter/material.dart';

/// 사진 선택 타일 — Material + InkWell + Ink, 터치는 InkWell이 받도록
/// 내부 콘텐츠는 [IgnorePointer]로 감싼다.
class PhotoPickTile extends StatelessWidget {
  const PhotoPickTile({
    super.key,
    required this.onTap,
    required this.decoration,
    required this.placeholder,
    this.imagePath,
    this.height = 140,
    this.expand = false,
    this.borderRadius = 16,
    this.logTag = 'PhotoPickTile',
  });

  final double height;
  final bool expand;
  final VoidCallback onTap;
  final BoxDecoration decoration;
  final Widget placeholder;
  final String? imagePath;
  final double borderRadius;
  final String logTag;

  @override
  Widget build(BuildContext context) {
    print('[$logTag] 빌드 완료');
    final imageHeight = expand ? null : height;
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: IgnorePointer(
        child: imagePath != null
            ? Image.file(
                File(imagePath!),
                fit: BoxFit.cover,
                width: double.infinity,
                height: imageHeight,
              )
            : placeholder,
      ),
    );

    Widget ink = Ink(
      width: expand ? null : double.infinity,
      height: imageHeight,
      decoration: decoration,
      child: expand ? SizedBox.expand(child: content) : content,
    );

    if (expand) {
      ink = SizedBox.expand(child: ink);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('[Tap] 감지됨 ($logTag)');
          onTap();
        },
        borderRadius: BorderRadius.circular(borderRadius),
        child: ink,
      ),
    );
  }
}
