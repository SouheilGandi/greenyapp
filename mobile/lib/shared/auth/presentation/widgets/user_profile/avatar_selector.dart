import 'dart:io';
import 'package:flutter/material.dart';

//TODO save the uploaded photo to the phone's cache
class AvatarSelector extends StatelessWidget {
  final File? pickedImage;
  final String? imageUrl;
  final String initials;
  final VoidCallback onPick;

  const AvatarSelector({
    super.key,
    this.pickedImage,
    this.imageUrl,
    required this.initials,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final double size = 120;
    final ImageProvider? provider =
        pickedImage != null
            ? FileImage(pickedImage!)
            : (imageUrl != null && imageUrl!.isNotEmpty
                ? NetworkImage(imageUrl!)
                : null);

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: size / 2,
              backgroundColor: Colors.white,
              backgroundImage: provider,
              child:
                  provider == null
                      ? Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.black,
                        ),
                      )
                      : null,
            ),
            Positioned(
              right: 6,
              bottom: 0,
              child: Material(
                shape: const CircleBorder(),
                elevation: 3,
                color: Colors.white,
                child: InkWell(
                  onTap: onPick,
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 20,
                      color: Color.fromARGB(255, 0, 156, 78),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
