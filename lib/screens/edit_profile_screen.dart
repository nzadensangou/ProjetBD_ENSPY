import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late TextEditingController _locationController;

  bool _isSaving = false;
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _ageController = TextEditingController();
    _locationController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        _nameController.text = user.name;
        _phoneController.text = user.phone;
        _emailController.text = user.email ?? '';
        _ageController.text = user.age?.toString() ?? '';
        _locationController.text = user.location ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Map<String, String> _validateFields() {
    final errors = <String, String>{};

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      errors['name'] = 'Le nom est requis';
    } else if (name.length < 2) {
      errors['name'] = 'Minimum 2 caractères';
    } else if (name.length > 50) {
      errors['name'] = 'Maximum 50 caractères';
    }

    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      errors['phone'] = 'Le téléphone est requis';
    } else if (!RegExp(r'^\+?[0-9\s\-()]{8,}$').hasMatch(phone)) {
      errors['phone'] = 'Format invalide';
    }

    final email = _emailController.text.trim();
    if (email.isNotEmpty && !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      errors['email'] = 'Email invalide';
    }

    final age = _ageController.text.trim();
    if (age.isNotEmpty) {
      final ageInt = int.tryParse(age);
      if (ageInt == null || ageInt < 13 || ageInt > 120) {
        errors['age'] = 'Âge invalide (13-120)';
      }
    }

    return errors;
  }

  void _saveProfile() async {
    final errors = _validateFields();

    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      ref
          .read(authProvider.notifier)
          .updateUserProfile(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
            age: _ageController.text.trim().isEmpty
                ? null
                : int.parse(_ageController.text.trim()),
            location: _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
          );

      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil mis à jour avec succès'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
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

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    required String key,
    required bool required,
    TextInputType keyboardType = TextInputType.text,
    String hint = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(color: AppColors.error, fontSize: 13),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: !_isSaving,
          keyboardType: keyboardType,
          onChanged: (_) {
            if (_errors.containsKey(key)) {
              setState(() => _errors.remove(key));
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textTertiary),
            errorText: _errors[key],
            errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _errors.containsKey(key)
                    ? AppColors.error
                    : AppColors.surfaceSecondary,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            filled: true,
            fillColor: AppColors.surfaceSecondary,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Modifier profil',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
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
                      'Enregistrer',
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                'Veuillez remplir les champs avec vos informations à jour',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Nom (requis)
              _buildTextField(
                'Nom',
                _nameController,
                key: 'name',
                required: true,
                hint: 'Votre nom complet',
              ),
              const SizedBox(height: 16),

              // Téléphone (requis)
              _buildTextField(
                'Téléphone',
                _phoneController,
                key: 'phone',
                required: true,
                keyboardType: TextInputType.phone,
                hint: '+237 6XX XXX XXX',
              ),
              const SizedBox(height: 16),

              // Email (optionnel)
              _buildTextField(
                'Email',
                _emailController,
                key: 'email',
                required: false,
                keyboardType: TextInputType.emailAddress,
                hint: 'votre.email@exemple.com',
              ),
              const SizedBox(height: 16),

              // Âge (optionnel)
              _buildTextField(
                'Âge',
                _ageController,
                key: 'age',
                required: false,
                keyboardType: TextInputType.number,
                hint: '25',
              ),
              const SizedBox(height: 16),

              // Localisation (optionnel)
              _buildTextField(
                'Localisation',
                _locationController,
                key: 'location',
                required: false,
                hint: 'Votre ville/région',
              ),
              const SizedBox(height: 32),

              // Info box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Les champs marqués d\'un * sont obligatoires. Les autres sont optionnels.',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
