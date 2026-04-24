import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../services/media_service.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  bool _isEditing = false;
  bool _isSaving = false;
  Map<String, String> _errors = {};
  String? _profilePhotoUrl; // For preview during edit

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        _nameController.text = user.name;
        _phoneController.text = user.phone;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Validate profile fields
  Map<String, String> _validateProfile() {
    final errors = <String, String>{};

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      errors['name'] = 'Le nom est requis';
    } else if (name.length < 2) {
      errors['name'] = 'Le nom doit avoir au moins 2 caractères';
    } else if (name.length > 50) {
      errors['name'] = 'Le nom ne doit pas dépasser 50 caractères';
    }

    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      errors['phone'] = 'Le numéro est requis';
    } else if (!RegExp(r'^\+?[0-9\s\-()]{8,}$').hasMatch(phone)) {
      errors['phone'] = 'Format de numéro invalide';
    }

    return errors;
  }

  void _saveProfile() async {
    final errors = _validateProfile();

    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay

      ref.read(authProvider.notifier).updateUserProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        photo: _profilePhotoUrl,
      );

      if (mounted) {
        setState(() {
          _isEditing = false;
          _isSaving = false;
          _errors = {};
          _profilePhotoUrl = null; // Reset for next edit
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil mis à jour avec succès'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Se déconnecter',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter ?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
            },
            child: const Text(
              'Déconnecter',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _selectProfilePhoto() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () async {
                Navigator.pop(ctx);
                final picker = ImagePicker();
                final file = await picker.pickImage(source: ImageSource.gallery);
                if (file != null && mounted) {
                  await _uploadProfilePhoto(File(file.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Caméra'),
              onTap: () async {
                Navigator.pop(ctx);
                final picker = ImagePicker();
                final file = await picker.pickImage(source: ImageSource.camera);
                if (file != null && mounted) {
                  await _uploadProfilePhoto(File(file.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadProfilePhoto(File file) async {
    setState(() => _isSaving = true);

    try {
      final mediaService = MediaService();
      final photoUrl = await mediaService.uploadImage(file);

      if (mounted) {
        setState(() {
          _profilePhotoUrl = photoUrl;
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          AppStrings.settingsSettings,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: _isSaving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text(
                        AppStrings.settingsSave,
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile section
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.surface, AppColors.background],
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Column(
                children: [
                  // Avatar with optional change button
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: _getAvatarColor(user.id),
                        child: (_profilePhotoUrl != null && _profilePhotoUrl!.isNotEmpty) ||
                                (user.photo != null && user.photo!.isNotEmpty)
                            ? ClipOval(
                                child: Image.network(
                                  _profilePhotoUrl ?? user.photo!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Text(
                                    user.avatar,
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.background,
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                user.avatar,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.background,
                                ),
                              ),
                      ),
                      if (_isEditing)
                        Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(6),
                          child: GestureDetector(
                            onTap: _isSaving ? null : _selectProfilePhoto,
                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Name and phone
                  if (_isEditing)
                    Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          enabled: !_isSaving,
                          onChanged: (_) {
                            // Clear error when user starts typing
                            if (_errors.containsKey('name')) {
                              setState(() => _errors.remove('name'));
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Nom *',
                            labelStyle: const TextStyle(
                              color: AppColors.textTertiary,
                            ),
                            hintText: 'Entrez votre nom',
                            hintStyle: const TextStyle(
                              color: AppColors.textTertiary,
                            ),
                            errorText: _errors['name'],
                            errorStyle: const TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errors.containsKey('name')
                                    ? AppColors.error
                                    : AppColors.surfaceSecondary,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errors.containsKey('name')
                                    ? AppColors.error
                                    : AppColors.surfaceSecondary,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: AppColors.surfaceSecondary,
                          ),
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _phoneController,
                          enabled: !_isSaving,
                          onChanged: (_) {
                            // Clear error when user starts typing
                            if (_errors.containsKey('phone')) {
                              setState(() => _errors.remove('phone'));
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Téléphone *',
                            labelStyle: const TextStyle(
                              color: AppColors.textTertiary,
                            ),
                            hintText: '+237 6XX XXX XXX',
                            hintStyle: const TextStyle(
                              color: AppColors.textTertiary,
                            ),
                            errorText: _errors['phone'],
                            errorStyle: const TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errors.containsKey('phone')
                                    ? AppColors.error
                                    : AppColors.surfaceSecondary,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errors.containsKey('phone')
                                    ? AppColors.error
                                    : AppColors.surfaceSecondary,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: AppColors.surfaceSecondary,
                          ),
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.phone,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textTertiary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Settings section
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  // Mon compte
                  _SettingsTile(
                    icon: '👤',
                    title: 'Mon compte',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    },
                  ),

                  // Logout
                  _SettingsTile(
                    icon: '🚪',
                    title: AppStrings.settingsLogout,
                    isDanger: true,
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAvatarColor(String id) {
    const colors = [
      Color(0xFF00FF99),
      Color(0xFFFF6B6B),
      Color(0xFFFFD93D),
      Color(0xFF6C63FF),
      Color(0xFFFF9F43),
      Color(0xFF48DBFB),
    ];
    return colors[id.hashCode % colors.length];
  }
}

class _SettingsTile extends StatelessWidget {
  final String icon;
  final String title;
  final bool isDanger;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.surfaceSecondary)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: isDanger ? AppColors.error : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              '›',
              style: TextStyle(
                fontSize: 16,
                color: isDanger ? AppColors.error : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
