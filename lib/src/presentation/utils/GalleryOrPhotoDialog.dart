import 'package:flutter/material.dart';

Future<void> GalleryOrPhotoDialog(
  BuildContext context,
  Function() pickImage,
  Function() takePhoto,
) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: const Text(
          'Selecciona una opción',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          _customDialogButton(
            icon: Icons.photo,
            label: 'Galería',
            onPressed: () {
              Navigator.pop(context);
              pickImage();
            },
          ),
          _customDialogButton(
            icon: Icons.camera_alt,
            label: 'Cámara',
            onPressed: () {
              Navigator.pop(context);
              takePhoto();
            },
          ),
        ],
      );
    },
  );
}

Widget _customDialogButton({
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
}) {
  return TextButton(
    onPressed: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF25D366), Color(0xFF128C7E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
