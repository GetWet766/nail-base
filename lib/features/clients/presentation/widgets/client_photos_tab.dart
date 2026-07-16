import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';

class ClientPhotosTab extends StatelessWidget {
  final List<String> photos;
  final ValueSetter<String> onViewPhoto;

  const ClientPhotosTab({
    super.key,
    required this.photos,
    required this.onViewPhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return const Center(child: Text('Фотографии работ отсутствуют.'));
    }

    final safePadding = MediaQuery.paddingOf(context);
    final double totalTopPadding = safePadding.top + 16;
    final double totalBottomPadding =
        safePadding.bottom + kFloatingActionButtonSize + 12 + 16;

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16, totalTopPadding, 16, totalBottomPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final path = photos[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GestureDetector(
            onTap: () => onViewPhoto(path),
            child: Image.file(File(path), fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
