import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerWidget extends StatefulWidget {
  final XFile? initialFile;
  final String? initialUrl;
  final ValueChanged<XFile?> onChanged;
  const ImagePickerWidget({super.key, this.initialFile, this.initialUrl, required this.onChanged});

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  XFile? _file;
  Uint8List? _previewBytes;

  @override
  void initState() {
    super.initState();
    _file = widget.initialFile;
    if (widget.initialFile != null) {
      _loadBytes(widget.initialFile!);
    }
  }

  Future<void> _loadBytes(XFile file) async {
    final b = await file.readAsBytes();
    setState(() {
      _previewBytes = b;
    });
  }

  Future<void> _pick() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        setState(() {
          _file = picked;
        });
        await _loadBytes(picked);
        widget.onChanged(picked);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Image pick error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget preview;
    if (_previewBytes != null) {
      preview = Image.memory(_previewBytes!, fit: BoxFit.cover);
    } else if (widget.initialUrl != null && widget.initialUrl!.isNotEmpty) {
      preview = Image.network(widget.initialUrl!, fit: BoxFit.cover);
    } else {
      preview = Container(color: theme.colorScheme.surface);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: preview,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          onPressed: _pick,
          child: const Text('Pick Image'),
        ),
      ],
    );
  }
}
