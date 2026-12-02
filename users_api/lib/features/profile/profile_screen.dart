import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  final _prefs = SharedPreferencesAsync();

  File? _avatar;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    final path = await _prefs.getString('avatarPath');

    if (path == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/avatar.jpg');
    final exists = await file.exists();

    if (!mounted || !exists) return;

    setState(() {
      _avatar = file;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;

    setState(() {
      _busy = true;
    });

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );

      if (picked == null || !mounted) return;

      final directory = await getApplicationDocumentsDirectory();

      final saved = await File(picked.path)
          .copy('${directory.path}/avatar.jpg');

      await _prefs.setString('avatarPath', saved.path);

      final image = FileImage(saved);
      await image.evict();

      if (!mounted) return;

      setState(() {
        _avatar = saved;
      });

      _showMessage('Profile photo saved');
    } catch (_) {
      _showMessage('Could not save the photo');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_busy) return;

    final status = await Permission.camera.request();

    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
        await _pickPhoto(ImageSource.camera);

      case PermissionStatus.denied:
        _showMessage('Camera permission is required to take a photo.');

      case PermissionStatus.permanentlyDenied:
        await _showPermissionDialog();

      case PermissionStatus.restricted:
        _showMessage('Camera access is restricted by the system.');

      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        _showMessage('Full camera access is required.');
    }
  }

  Future<void> _showPermissionDialog() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'Camera access has been permanently denied. '
          'Please enable it in application settings.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );

    if (openSettings == true && mounted) {
      final opened = await openAppSettings();

      if (!opened) {
        _showMessage('Could not open settings');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _avatar;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),

          Center(
            child: CircleAvatar(
              radius: 65,
              backgroundImage: avatar == null ? null : FileImage(avatar),
              child: avatar == null
                  ? const Text('U', style: TextStyle(fontSize: 48))
                  : null,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'My Profile',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 32),

          OutlinedButton.icon(
            onPressed: _busy ? null : () => _pickPhoto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photo'),
          ),

          const SizedBox(height: 12),

          FilledButton.icon(
            onPressed: _busy ? null : _takePhoto,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take photo'),
          ),

          if (_busy) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
