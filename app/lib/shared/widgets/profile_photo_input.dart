import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef ProfilePhotoChanged = void Function(Uint8List bytes, String? format);

class ProfilePhotoInput extends StatefulWidget {
  final Uint8List? initialBytes;
  final String? initialFormat;
  final String? imageUrl;
  final bool enabled;
  final ProfilePhotoChanged? onChanged;

  const ProfilePhotoInput({
    super.key,
    this.initialBytes,
    this.initialFormat,
    this.imageUrl,
    this.enabled = true,
    this.onChanged,
  });

  @override
  State<ProfilePhotoInput> createState() => _ProfilePhotoInputState();
}

class _ProfilePhotoInputState extends State<ProfilePhotoInput> {
  final _picker = ImagePicker();
  Uint8List? _imageBytes;
  String? _imageFormat;

  @override
  void initState() {
    super.initState();
    _imageBytes = widget.initialBytes;
    _imageFormat = widget.initialFormat;
  }

  @override
  void didUpdateWidget(covariant ProfilePhotoInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialBytes != widget.initialBytes ||
        oldWidget.initialFormat != widget.initialFormat ||
        oldWidget.imageUrl != widget.imageUrl) {
      _imageBytes = widget.initialBytes;
      _imageFormat = widget.initialFormat;
    }
  }

  Future<void> _pickPhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;

    if (bytes.length > 5 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La foto de perfil no debe superar 5 MB.'),
        ),
      );
      return;
    }

    final format = RegExp(r'\.([^.]+)$')
        .firstMatch(image.name)
        ?.group(1)
        ?.toLowerCase();

    setState(() {
      _imageBytes = bytes;
      _imageFormat = format;
    });
    widget.onChanged?.call(bytes, _imageFormat);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.enabled ? _pickPhoto : null,
      child: CustomPaint(
        painter: _DashedBorderPainter(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFE0E0E0),
                    child: ClipOval(
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: _buildImage(),
                      ),
                    ),
                  ),
                  if (widget.enabled)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEA3A3F),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.enabled
                          ? 'Sube una selfie o foto clara'
                          : 'Foto de perfil',
                      style: const TextStyle(
                        color: Color(0xFF6B6B6B),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.enabled
                          ? 'Formatos JPG, PNG. Rostro visible sin gorra ni lentes.'
                          : 'No se puede cambiar desde esta pantalla.',
                      style: const TextStyle(
                        color: Color(0xFF6B6B6B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_imageBytes != null) {
      return Image.memory(
        _imageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    final imageUrl = widget.imageUrl;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() =>
      const Icon(Icons.person, color: Colors.white, size: 36);
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFFF7F7F7));

    final paint = Paint()
      ..color = const Color(0xFFCFCFCF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
