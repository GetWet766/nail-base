import 'dart:io';
import 'package:flutter/material.dart';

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

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
