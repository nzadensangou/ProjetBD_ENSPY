import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class EditSettingsScreen extends ConsumerStatefulWidget {
  final UserModel user;

  const EditSettingsScreen({super.key, required this.user});

  @override
  ConsumerState<EditSettingsScreen> createState() => _EditSettingsScreenState();
}

class _EditSettingsScreenState extends ConsumerState<EditSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _emailController;
  late TextEditingController _locationController;
  var _formErrors = <String, String>{};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _ageController = TextEditingController(
      text: widget.user.age?.toString() ?? '',
    );
    _emailController = TextEditingController(text: widget.user.email ?? '');
    _locationController = TextEditingController(
      text: widget.user.location ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _validateAndSave() {
    final errors = <String, String>{};
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();
    final email = _emailController.text.trim();

    // Validate name
    if (name.isEmpty) {
      errors['name'] = 'Le nom est requis';
    } else if (name.length < 2) {
      errors['name'] = 'Min 2 caractères';
    } else if (name.length > 50) {
      errors['name'] = 'Max 50 caractères';
    }

    // Validate age (optional but must be valid if provided)
    if (ageText.isNotEmpty) {
      try {
        final age = int.parse(ageText);
        if (age < 13 || age > 120) {
          errors['age'] = 'L\'âge doit être entre 13 et 120';
        }
      } catch (e) {
        errors['age'] = 'L\'âge doit être un nombre';
      }
    }

    // Validate email (optional but must be valid if provided)
    if (email.isNotEmpty) {
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(email)) {
        errors['email'] = 'Email invalide';
      }
    }

    if (errors.isNotEmpty) {
      setState(() => _formErrors = errors);
      return;
    }

    // Save changes
    ref
        .read(authProvider.notifier)
        .updateUserProfile(
          name: name,
          phone: widget.user.phone,
          age: ageText.isNotEmpty ? int.parse(ageText) : null,
          email: email.isNotEmpty ? email : null,
          location: _locationController.text.trim().isNotEmpty
              ? _locationController.text.trim()
              : null,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil mis à jour avec succès'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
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
          'Modifier le profil',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nom (required)
              _buildTextField(
                label: 'Nom *',
                controller: _nameController,
                hint: 'Entrez votre nom',
                errorKey: 'name',
                onChanged: (_) {
                  if (_formErrors.containsKey('name')) {
                    setState(() => _formErrors.remove('name'));
                  }
                },
              ),
              const SizedBox(height: 16),

              // Numéro de téléphone (read-only)
              _buildReadOnlyField(
                label: 'Numéro de téléphone',
                value: widget.user.phone,
              ),
              const SizedBox(height: 16),

              // Âge (optional)
              _buildTextField(
                label: 'Âge (optionnel)',
                controller: _ageController,
                hint: 'Ex: 25',
                keyboardType: TextInputType.number,
                errorKey: 'age',
                onChanged: (_) {
                  if (_formErrors.containsKey('age')) {
                    setState(() => _formErrors.remove('age'));
                  }
                },
              ),
              const SizedBox(height: 16),

              // Email (optional)
              _buildTextField(
                label: 'Email (optionnel)',
                controller: _emailController,
                hint: 'Ex: email@exemple.com',
                keyboardType: TextInputType.emailAddress,
                errorKey: 'email',
                onChanged: (_) {
                  if (_formErrors.containsKey('email')) {
                    setState(() => _formErrors.remove('email'));
                  }
                },
              ),
              const SizedBox(height: 16),

              // Localisation (optional)
              _buildTextField(
                label: 'Localisation (optionnel)',
                controller: _locationController,
                hint: 'Ex: Paris, France',
                errorKey: 'location',
                onChanged: (_) {
                  if (_formErrors.containsKey('location')) {
                    setState(() => _formErrors.remove('location'));
                  }
                },
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _validateAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Enregistrer',
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required String errorKey,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    final hasError = _formErrors.containsKey(errorKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textTertiary),
            errorText: hasError ? _formErrors[errorKey] : null,
            errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.error : AppColors.surfaceSecondary,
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
              vertical: 10,
            ),
          ),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.surfaceSecondary),
          ),
          child: Text(
            value,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
